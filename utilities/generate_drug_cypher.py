"""Create a single Neo4j Aura Query statement from the drug relations CSV."""

import csv
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "knowledge_data" / "drug_indication_relations.csv"
TARGET = ROOT / "knowledge_data" / "kg_13_drug_indication_graph.cypher"


def main() -> None:
    with SOURCE.open(encoding="utf-8-sig", newline="") as handle:
        rows = list(csv.DictReader(handle))

    if not rows or any(row["relation"] != "indication" for row in rows):
        raise ValueError("Expected nonempty CSV with only indication relations")

    fields = (
        "x_index", "x_id", "x_type", "x_name", "x_source",
        "y_index", "y_id", "y_type", "y_name", "y_source",
        "relation", "display_relation",
    )
    # Cypher map keys are identifiers; JSON's quoted keys are not valid here.
    cypher_rows = [
        "  {" + ", ".join(
            f"{key}: {json.dumps(row[key], ensure_ascii=False)}" for key in fields
        ) + "}"
        for row in rows
    ]
    payload = "[\n" + ",\n".join(cypher_rows) + "\n]"

    query = f"""// Generated from dataset/diabetes_drug_relations.csv by scripts/build_drug_cypher.py.
// Run the entire file as one statement after files 01-12. Re-running is safe.
UNWIND {payload} AS row
MERGE (disease:Disease {{y_id: row.y_id}})
SET disease.y_index = toInteger(row.y_index),
    disease.y_name = row.y_name,
    disease.y_type = row.y_type,
    disease.y_source = row.y_source
MERGE (drug:Drug {{x_id: row.x_id}})
SET drug.x_index = toInteger(row.x_index),
    drug.x_name = row.x_name,
    drug.x_type = row.x_type,
    drug.x_source = row.x_source
MERGE (disease)-[indication:INDICATION]->(drug)
SET indication.relation = row.relation,
    indication.display_relation = row.display_relation
RETURN count(DISTINCT disease) AS diseases,
       count(DISTINCT drug) AS drugs,
       count(indication) AS indications;
"""
    TARGET.write_text(query, encoding="utf-8")
    print(f"Wrote {TARGET.name}: {len(rows)} relations")


if __name__ == "__main__":
    main()
