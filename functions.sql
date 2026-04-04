-- Function to remove diacritics and normalize spaces
CREATE OR REPLACE FUNCTION contact_center.clean_text_basic(text STRING)
RETURNS STRING
AS (
  TRIM(
    REGEXP_REPLACE(
      REGEXP_REPLACE(
        REGEXP_REPLACE(
          NORMALIZE(UPPER(text), NFD),
          r"\pM",
          ""  -- remove accents
        ),
        r"[.]",
        ""  -- remove dots
      ),
      r"\s+",
      " "  -- normalize spaces
    ))
);

-- Function to standardize and correct text
CREATE OR REPLACE FUNCTION contact_center.normalize_service(text STRING)
RETURNS STRING
AS (
  TRIM(
    REPLACE(
      REPLACE(
        REGEXP_REPLACE(
          REGEXP_REPLACE(
            REGEXP_REPLACE(
              REGEXP_REPLACE(
                REPLACE(
                  REPLACE(
                    contact_center.clean_text_basic(text),
                    "RED:Y",
                    "RE:DY"),
                  "–",
                  "-"),
                r"\bNEG\b",
                "NEGOCIOS"),
              r"^-",
              ""),
            r"\s+",
            " "),
          r'\bSOL\b|SOLUCOES',
          ""),
        "ASSIST TECN",
        "ASSIST TECNICA"),
      "FSM",
      ""))
);

-- Function to remove unnecessary text from service column
CREATE OR REPLACE FUNCTION contact_center.clean_service(service STRING)
RETURNS STRING
AS (
  TRIM(
    REGEXP_REPLACE(
      REGEXP_REPLACE(
        REGEXP_REPLACE(
          REPLACE(
            REPLACE(
              REGEXP_REPLACE(
                REPLACE(
                  REPLACE(
                    REPLACE(
                      REPLACE(
                        service,
                        " + ",
                        "+"),
                      "PACK EDP",
                      "PACK"),
                    "60M",
                    ""),
                  "ONESHOT",
                  ""),
                r"\s*(\d{2}|\d{4})",
                ""),
              "NAO USAR ",
              ""),
            "NAO UTILIZAR ",
            ""),
          r"^-",
          ""),
        r"\s*\([^)]*\)",
        ""),
      r"\s+",
      " "))
);

-- Function to standardize column Operation_Level_3
CREATE OR REPLACE FUNCTION contact_center.clean_operation_level(
  operation_level STRING)
RETURNS STRING
AS (
  TRIM(
    REPLACE(
      REGEXP_REPLACE(
        REGEXP_REPLACE(
          REGEXP_REPLACE(
            REPLACE(
              operation_level,
              "2A",
              "2ª"),
            r"\s*/\s*",
            "/"),
          "PEDIDO DE REEMBOLSO",
          "REEMBOLSO"),
        "COMUNICACAO/CONFIRMACAO DE LEITURAS",
        "LEITURAS - COMUNICACAO"),
      "RESCISAO/DENUNCIA",
      "CONTRATO - RESCISAO"))
);
