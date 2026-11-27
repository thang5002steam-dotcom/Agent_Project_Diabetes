import sys
from pathlib import Path

# Đảm bảo thư mục gốc dự án luôn nằm trong sys.path khi chạy script trực tiếp
PROJECT_ROOT = Path(__file__).resolve().parent.parent.parent
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from dotenv import load_dotenv

# Tự động nạp biến môi trường từ .env
env_path = PROJECT_ROOT / ".env"
load_dotenv(dotenv_path=env_path)

from medical_core.graph_db.neo4j_client import NEO4J_DATABASE, close_neo4j_driver, get_driver


def split_cypher_ignoring_strings(text: str) -> list[str]:
    """
    Tách các câu lệnh Cypher dựa vào dấu chấm phẩy ';' ở cuối lệnh,
    nhưng bỏ qua các dấu ';' nằm bên trong chuỗi nháy kép ("...") hoặc nháy đơn ('...').
    """
    statements = []
    current = []
    in_single_quote = False
    in_double_quote = False
    in_line_comment = False

    i = 0
    n = len(text)
    while i < n:
        char = text[i]

        # Xử lý comment dòng //
        if not in_single_quote and not in_double_quote:
            if char == "/" and i + 1 < n and text[i + 1] == "/":
                in_line_comment = True
                i += 2
                continue

        if in_line_comment:
            if char == "\n":
                in_line_comment = False
                current.append("\n")
            i += 1
            continue

        # Xử lý chuỗi nháy đơn '
        if char == "'" and not in_double_quote:
            # Kiểm tra escape backslash
            if i == 0 or text[i - 1] != "\\":
                in_single_quote = not in_single_quote

        # Xử lý chuỗi nháy kép "
        elif char == '"' and not in_single_quote:
            if i == 0 or text[i - 1] != "\\":
                in_double_quote = not in_double_quote

        # Nếu gặp ';' bên ngoài chuỗi -> đây là điểm kết thúc câu lệnh Cypher
        elif char == ";" and not in_single_quote and not in_double_quote:
            stmt = "".join(current).strip()
            if stmt:
                statements.append(stmt)
            current = []
            i += 1
            continue

        current.append(char)
        i += 1

    # Thêm câu lệnh cuối cùng nếu không có dấu ; ở cuối
    stmt = "".join(current).strip()
    if stmt:
        statements.append(stmt)

    return statements


def clean_and_extract_cypher(content: str) -> list[str]:
    """
    Trích xuất các câu lệnh Cypher độc lập và loại bỏ các dòng comment thuần túy.
    """
    return split_cypher_ignoring_strings(content)


def load_cypher_file(file_path: Path | str) -> bool:
    """
    Đọc và nạp một file .cypher vào Neo4j.
    """
    path = Path(file_path)
    if not path.exists():
        print(f"❌ File không tồn tại: {path}")
        return False

    print(f"\n📂 Đang nạp: {path.name}...")
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()

    statements = clean_and_extract_cypher(content)
    print(f"   Tìm thấy {len(statements)} câu lệnh Cypher thực thi.")

    driver = get_driver()
    db = NEO4J_DATABASE if NEO4J_DATABASE else None

    fail_count = 0
    with driver.session(database=db) as session:
        for idx, stmt in enumerate(statements, 1):
            try:
                result = session.run(stmt)
                summary = result.consume()
                print(
                    f"   ✓ Lệnh {idx}: Thành công (+{summary.counters.nodes_created} nodes, +{summary.counters.relationships_created} rels)."
                )
            except Exception as e:
                fail_count += 1
                print(f"   ❌ Lỗi ở câu lệnh {idx}: {e}")

    return fail_count == 0


def load_cypher_files(file_paths: list[Path | str]):
    """
    Nạp danh sách các file .cypher theo thứ tự vào Neo4j.
    """
    print(f"🚀 Bắt đầu nạp {len(file_paths)} file Cypher vào Neo4j...")
    total_files = len(file_paths)
    success_files = 0

    driver = get_driver()
    db = NEO4J_DATABASE if NEO4J_DATABASE else None

    with driver.session(database=db) as session:
        for idx, file_path in enumerate(file_paths, 1):
            path = Path(file_path)
            if not path.exists():
                print(f"[{idx}/{total_files}] ❌ Bỏ qua: File không tồn tại -> {path}")
                continue

            print(f"\n[{idx}/{total_files}] 📂 Đang nạp file: {path.name}")
            try:
                with open(path, "r", encoding="utf-8") as f:
                    content = f.read()

                statements = clean_and_extract_cypher(content)
                file_fail = 0

                for s_idx, stmt in enumerate(statements, 1):
                    try:
                        result = session.run(stmt)
                        summary = result.consume()
                        print(
                            f"   ✓ Lệnh {s_idx}/{len(statements)} OK (+{summary.counters.nodes_created} nodes, +{summary.counters.relationships_created} rels)"
                        )
                    except Exception as err:
                        file_fail += 1
                        print(f"   ❌ Lỗi ở lệnh {s_idx}: {err}")

                if file_fail == 0:
                    success_files += 1
                    print(f"   👉 Hoàn tất thành công: {path.name}")
                else:
                    print(f"   ⚠️ File {path.name} có {file_fail} lỗi.")

            except Exception as ex:
                print(f"   ❌ Gặp lỗi khi đọc file {path.name}: {ex}")

    print("\n" + "=" * 60)
    print(
        f"🎉 TỔNG KẾT: Đã nạp thành công {success_files}/{total_files} file Cypher vào Neo4j."
    )
    print("=" * 60)


def load_all_cypher_in_dir(directory: Path | str | None = None):
    """
    Quét và tự động nạp tất cả các file .cypher trong thư mục được chỉ định (mặc định knowledge_data/).
    """
    if directory is None:
        directory = PROJECT_ROOT / "knowledge_data"
    else:
        directory = Path(directory)

    if not directory.exists() or not directory.is_dir():
        print(f"❌ Thư mục không tồn tại: {directory}")
        return

    cypher_files = sorted(list(directory.glob("*.cypher")))

    if not cypher_files:
        print(f"ℹ️ Không tìm thấy file .cypher nào trong: {directory}")
        return

    print(f"🔍 Tìm thấy {len(cypher_files)} file .cypher trong '{directory.name}/':")
    for f in cypher_files:
        print(f"   - {f.name}")

    load_cypher_files(cypher_files)


# Danh sách 13 file Cypher được sắp xếp theo đúng thứ tự phụ thuộc
CYPHER_FILES_TO_LOAD = [
    ### Website Vinmec ###
    PROJECT_ROOT / "knowledge_data" / "kg_01_diabetes_types_p1.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_02_diabetes_types_p2.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_03_early_symptoms.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_04_common_medications.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_05_disease_overview.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_06_recommended_vegetables.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_07_herbs_supplements.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_08_healthy_fruits.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_09_annual_vaccines.cypher",
    ### PDF Guidelines ###
    PROJECT_ROOT / "knowledge_data" / "kg_10_moh_type2_protocol.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_11_ndss_complications.cypher",
    PROJECT_ROOT / "knowledge_data" / "kg_12_ndss_glucose_monitoring.cypher",
    ### Drug Graph ###
    PROJECT_ROOT / "knowledge_data" / "kg_13_drug_indication_graph.cypher",
]


if __name__ == "__main__":
    try:
        if len(sys.argv) > 1:
            target_path = Path(sys.argv[1])
            if target_path.is_file():
                load_cypher_file(target_path)
            elif target_path.is_dir():
                load_all_cypher_in_dir(target_path)
        else:
            # Nạp tuần tự theo danh sách 9 file được chỉ định cụ thể
            print("📋 Danh sách file Cypher cần nạp:")
            for idx, f in enumerate(CYPHER_FILES_TO_LOAD, 1):
                print(f"  {idx}. {f.name}")
            print("-" * 50)
            load_cypher_files(CYPHER_FILES_TO_LOAD)
    finally:
        close_neo4j_driver()
