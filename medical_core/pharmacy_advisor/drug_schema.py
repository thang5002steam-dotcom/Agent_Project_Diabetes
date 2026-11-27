# Node labels
DISEASE_LABEL = "Disease"
DRUG_LABEL = "Drug"

# Relationship type
INDICATION_RELATION = "INDICATION"

# Graph schema
GRAPH_SCHEMA = """
Node properties:

Disease:
    y_id: STRING
    y_index: INTEGER
    y_name: STRING
    y_type: STRING
    y_source: STRING

Drug:
    x_id: STRING
    x_index: INTEGER
    x_name: STRING
    x_type: STRING
    x_source: STRING

Relationship properties:

INDICATION:
    relation: STRING
    display_relation: STRING

Relationship structure:

(:Disease)-[:INDICATION]->(:Drug)
"""
