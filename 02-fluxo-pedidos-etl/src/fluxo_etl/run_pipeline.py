from __future__ import annotations

import argparse
import csv
import json
import sqlite3
from dataclasses import dataclass
from datetime import date, datetime
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from pathlib import Path
from typing import Iterable


REQUIRED_FIELDS = {
    "pedido_id",
    "item_seq",
    "data_pedido",
    "cliente_id",
    "cliente_nome",
    "cidade",
    "uf",
    "produto_id",
    "produto_nome",
    "categoria",
    "quantidade",
    "preco_unitario",
    "desconto_percentual",
    "status",
    "origem_sistema",
}

VALID_STATUS = {"ABERTO", "FATURADO", "CANCELADO"}
MONEY = Decimal("0.01")


@dataclass(frozen=True)
class OrderItem:
    pedido_id: int
    item_seq: int
    data_pedido: date
    cliente_id: int
    cliente_nome: str
    cidade: str
    uf: str
    produto_id: int
    produto_nome: str
    categoria: str
    quantidade: Decimal
    preco_unitario: Decimal
    desconto_percentual: Decimal
    status: str
    origem_sistema: str

    @property
    def pedido_item_id(self) -> str:
        return f"{self.pedido_id}-{self.item_seq}"

    @property
    def mes_pedido(self) -> str:
        return self.data_pedido.strftime("%Y-%m")

    @property
    def valor_bruto(self) -> Decimal:
        return money(self.quantidade * self.preco_unitario)

    @property
    def valor_desconto(self) -> Decimal:
        return money(self.valor_bruto * (self.desconto_percentual / Decimal("100")))

    @property
    def valor_liquido(self) -> Decimal:
        return money(self.valor_bruto - self.valor_desconto)


def money(value: Decimal) -> Decimal:
    return value.quantize(MONEY, rounding=ROUND_HALF_UP)


def normalize_text(value: str) -> str:
    return " ".join(value.strip().split())


def parse_int(value: str, field_name: str) -> int:
    try:
        return int(value.strip())
    except (AttributeError, ValueError) as exc:
        raise ValueError(f"{field_name} deve ser inteiro") from exc


def parse_decimal(value: str, field_name: str) -> Decimal:
    cleaned = value.strip()
    if "," in cleaned and "." not in cleaned:
        cleaned = cleaned.replace(",", ".")

    try:
        parsed = Decimal(cleaned)
    except (AttributeError, InvalidOperation) as exc:
        raise ValueError(f"{field_name} deve ser numerico") from exc

    return parsed


def parse_date(value: str, field_name: str) -> date:
    try:
        return datetime.strptime(value.strip(), "%Y-%m-%d").date()
    except (AttributeError, ValueError) as exc:
        raise ValueError(f"{field_name} deve estar no formato YYYY-MM-DD") from exc


def require_text(row: dict[str, str], field_name: str) -> str:
    value = normalize_text(row.get(field_name, ""))
    if not value:
        raise ValueError(f"{field_name} e obrigatorio")
    return value


def build_order_item(row: dict[str, str]) -> OrderItem:
    item = OrderItem(
        pedido_id=parse_int(row["pedido_id"], "pedido_id"),
        item_seq=parse_int(row["item_seq"], "item_seq"),
        data_pedido=parse_date(row["data_pedido"], "data_pedido"),
        cliente_id=parse_int(row["cliente_id"], "cliente_id"),
        cliente_nome=require_text(row, "cliente_nome"),
        cidade=require_text(row, "cidade"),
        uf=require_text(row, "uf").upper(),
        produto_id=parse_int(row["produto_id"], "produto_id"),
        produto_nome=require_text(row, "produto_nome"),
        categoria=require_text(row, "categoria"),
        quantidade=parse_decimal(row["quantidade"], "quantidade"),
        preco_unitario=parse_decimal(row["preco_unitario"], "preco_unitario"),
        desconto_percentual=parse_decimal(row["desconto_percentual"], "desconto_percentual"),
        status=require_text(row, "status").upper(),
        origem_sistema=require_text(row, "origem_sistema").upper(),
    )

    if item.quantidade <= 0:
        raise ValueError("quantidade deve ser maior que zero")
    if item.preco_unitario < 0:
        raise ValueError("preco_unitario nao pode ser negativo")
    if not Decimal("0") <= item.desconto_percentual <= Decimal("100"):
        raise ValueError("desconto_percentual deve ficar entre 0 e 100")
    if item.status not in VALID_STATUS:
        raise ValueError(f"status invalido: {item.status}")
    if len(item.uf) != 2:
        raise ValueError("uf deve ter 2 caracteres")

    return item


def read_raw_orders(input_path: Path) -> list[OrderItem]:
    if not input_path.exists():
        raise FileNotFoundError(f"Arquivo nao encontrado: {input_path}")

    errors: list[str] = []
    items: list[OrderItem] = []

    with input_path.open(newline="", encoding="utf-8") as file:
        reader = csv.DictReader(file)
        missing = REQUIRED_FIELDS - set(reader.fieldnames or [])
        if missing:
            missing_list = ", ".join(sorted(missing))
            raise ValueError(f"Colunas obrigatorias ausentes: {missing_list}")

        for row_number, row in enumerate(reader, start=2):
            try:
                items.append(build_order_item(row))
            except ValueError as exc:
                errors.append(f"linha {row_number}: {exc}")

    if errors:
        preview = "\n".join(errors[:10])
        raise ValueError(f"Arquivo invalido com {len(errors)} erro(s):\n{preview}")
    if not items:
        raise ValueError("Arquivo sem registros para processar")

    seen: set[tuple[int, int]] = set()
    duplicates: list[str] = []
    for item in items:
        key = (item.pedido_id, item.item_seq)
        if key in seen:
            duplicates.append(item.pedido_item_id)
        seen.add(key)

    if duplicates:
        duplicate_list = ", ".join(sorted(duplicates))
        raise ValueError(f"Item de pedido duplicado: {duplicate_list}")

    return items


def create_schema(conn: sqlite3.Connection) -> None:
    conn.executescript(
        """
        CREATE TABLE IF NOT EXISTS dim_clientes (
            cliente_id INTEGER PRIMARY KEY,
            cliente_nome TEXT NOT NULL,
            cidade TEXT NOT NULL,
            uf TEXT NOT NULL,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        );

        CREATE TABLE IF NOT EXISTS dim_produtos (
            produto_id INTEGER PRIMARY KEY,
            produto_nome TEXT NOT NULL,
            categoria TEXT NOT NULL,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        );

        CREATE TABLE IF NOT EXISTS fato_pedidos (
            pedido_item_id TEXT PRIMARY KEY,
            pedido_id INTEGER NOT NULL,
            item_seq INTEGER NOT NULL,
            data_pedido TEXT NOT NULL,
            mes_pedido TEXT NOT NULL,
            cliente_id INTEGER NOT NULL,
            produto_id INTEGER NOT NULL,
            quantidade REAL NOT NULL,
            preco_unitario REAL NOT NULL,
            desconto_percentual REAL NOT NULL,
            valor_bruto REAL NOT NULL,
            valor_desconto REAL NOT NULL,
            valor_liquido REAL NOT NULL,
            status TEXT NOT NULL,
            origem_sistema TEXT NOT NULL,
            loaded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (cliente_id) REFERENCES dim_clientes(cliente_id),
            FOREIGN KEY (produto_id) REFERENCES dim_produtos(produto_id)
        );

        CREATE TABLE IF NOT EXISTS audit_cargas (
            carga_id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome_processo TEXT NOT NULL,
            registros_lidos INTEGER NOT NULL,
            clientes INTEGER NOT NULL,
            produtos INTEGER NOT NULL,
            valor_liquido_total REAL NOT NULL,
            status TEXT NOT NULL,
            loaded_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        );
        """
    )


def reset_schema(conn: sqlite3.Connection) -> None:
    conn.executescript(
        """
        DROP TABLE IF EXISTS audit_cargas;
        DROP TABLE IF EXISTS fato_pedidos;
        DROP TABLE IF EXISTS dim_produtos;
        DROP TABLE IF EXISTS dim_clientes;
        """
    )


def decimal_to_float(value: Decimal) -> float:
    return float(money(value))


def load_to_sqlite(items: Iterable[OrderItem], db_path: Path, replace: bool = True) -> dict[str, float | int | str]:
    item_list = list(items)
    db_path.parent.mkdir(parents=True, exist_ok=True)

    with sqlite3.connect(db_path) as conn:
        conn.execute("PRAGMA foreign_keys = ON")
        if replace:
            reset_schema(conn)
        create_schema(conn)

        clientes = {
            item.cliente_id: (item.cliente_id, item.cliente_nome, item.cidade, item.uf)
            for item in item_list
        }
        produtos = {
            item.produto_id: (item.produto_id, item.produto_nome, item.categoria)
            for item in item_list
        }

        conn.executemany(
            """
            INSERT INTO dim_clientes (cliente_id, cliente_nome, cidade, uf)
            VALUES (?, ?, ?, ?)
            ON CONFLICT(cliente_id) DO UPDATE SET
                cliente_nome = excluded.cliente_nome,
                cidade = excluded.cidade,
                uf = excluded.uf,
                updated_at = CURRENT_TIMESTAMP
            """,
            clientes.values(),
        )

        conn.executemany(
            """
            INSERT INTO dim_produtos (produto_id, produto_nome, categoria)
            VALUES (?, ?, ?)
            ON CONFLICT(produto_id) DO UPDATE SET
                produto_nome = excluded.produto_nome,
                categoria = excluded.categoria,
                updated_at = CURRENT_TIMESTAMP
            """,
            produtos.values(),
        )

        fact_rows = [
            (
                item.pedido_item_id,
                item.pedido_id,
                item.item_seq,
                item.data_pedido.isoformat(),
                item.mes_pedido,
                item.cliente_id,
                item.produto_id,
                decimal_to_float(item.quantidade),
                decimal_to_float(item.preco_unitario),
                decimal_to_float(item.desconto_percentual),
                decimal_to_float(item.valor_bruto),
                decimal_to_float(item.valor_desconto),
                decimal_to_float(item.valor_liquido),
                item.status,
                item.origem_sistema,
            )
            for item in item_list
        ]

        conn.executemany(
            """
            INSERT INTO fato_pedidos (
                pedido_item_id,
                pedido_id,
                item_seq,
                data_pedido,
                mes_pedido,
                cliente_id,
                produto_id,
                quantidade,
                preco_unitario,
                desconto_percentual,
                valor_bruto,
                valor_desconto,
                valor_liquido,
                status,
                origem_sistema
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(pedido_item_id) DO UPDATE SET
                data_pedido = excluded.data_pedido,
                mes_pedido = excluded.mes_pedido,
                cliente_id = excluded.cliente_id,
                produto_id = excluded.produto_id,
                quantidade = excluded.quantidade,
                preco_unitario = excluded.preco_unitario,
                desconto_percentual = excluded.desconto_percentual,
                valor_bruto = excluded.valor_bruto,
                valor_desconto = excluded.valor_desconto,
                valor_liquido = excluded.valor_liquido,
                status = excluded.status,
                origem_sistema = excluded.origem_sistema,
                loaded_at = CURRENT_TIMESTAMP
            """,
            fact_rows,
        )

        metrics = collect_metrics(conn)
        conn.execute(
            """
            INSERT INTO audit_cargas (
                nome_processo,
                registros_lidos,
                clientes,
                produtos,
                valor_liquido_total,
                status
            )
            VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                "etl_pedidos_csv",
                metrics["itens_pedido"],
                metrics["clientes"],
                metrics["produtos"],
                metrics["valor_liquido_total"],
                "SUCESSO",
            ),
        )
        conn.commit()

    return {"database": str(db_path), **metrics}


def collect_metrics(conn: sqlite3.Connection) -> dict[str, float | int]:
    row = conn.execute(
        """
        SELECT
            COUNT(*) AS itens_pedido,
            COUNT(DISTINCT pedido_id) AS pedidos,
            COUNT(DISTINCT cliente_id) AS clientes,
            COUNT(DISTINCT produto_id) AS produtos,
            ROUND(SUM(CASE WHEN status = 'FATURADO' THEN valor_liquido ELSE 0 END), 2) AS valor_liquido_total
        FROM fato_pedidos
        """
    ).fetchone()

    return {
        "itens_pedido": int(row[0] or 0),
        "pedidos": int(row[1] or 0),
        "clientes": int(row[2] or 0),
        "produtos": int(row[3] or 0),
        "valor_liquido_total": float(row[4] or 0),
    }


def export_report_csvs(db_path: Path, export_dir: Path) -> list[Path]:
    export_dir.mkdir(parents=True, exist_ok=True)
    queries = {
        "fato_pedidos.csv": """
            SELECT
                pedido_item_id,
                pedido_id,
                item_seq,
                data_pedido,
                mes_pedido,
                cliente_id,
                produto_id,
                quantidade,
                preco_unitario,
                desconto_percentual,
                valor_bruto,
                valor_desconto,
                valor_liquido,
                status,
                origem_sistema
            FROM fato_pedidos
            ORDER BY data_pedido, pedido_id, item_seq
        """,
        "resumo_mensal.csv": """
            SELECT
                mes_pedido,
                COUNT(DISTINCT pedido_id) AS pedidos,
                ROUND(SUM(CASE WHEN status = 'FATURADO' THEN valor_liquido ELSE 0 END), 2) AS faturamento_liquido,
                ROUND(SUM(CASE WHEN status = 'CANCELADO' THEN valor_liquido ELSE 0 END), 2) AS valor_cancelado,
                ROUND(SUM(valor_desconto), 2) AS desconto_total
            FROM fato_pedidos
            GROUP BY mes_pedido
            ORDER BY mes_pedido
        """,
        "ranking_clientes.csv": """
            SELECT
                c.cliente_id,
                c.cliente_nome,
                c.cidade,
                c.uf,
                COUNT(DISTINCT f.pedido_id) AS pedidos,
                ROUND(SUM(CASE WHEN f.status = 'FATURADO' THEN f.valor_liquido ELSE 0 END), 2) AS faturamento_liquido
            FROM fato_pedidos AS f
            INNER JOIN dim_clientes AS c
                ON c.cliente_id = f.cliente_id
            GROUP BY c.cliente_id, c.cliente_nome, c.cidade, c.uf
            ORDER BY faturamento_liquido DESC
        """,
        "qualidade_carga.csv": """
            SELECT
                carga_id,
                nome_processo,
                registros_lidos,
                clientes,
                produtos,
                valor_liquido_total,
                status,
                loaded_at
            FROM audit_cargas
            ORDER BY carga_id
        """,
    }

    exported: list[Path] = []
    with sqlite3.connect(db_path) as conn:
        for filename, query in queries.items():
            output_path = export_dir / filename
            cursor = conn.execute(query)
            headers = [column[0] for column in cursor.description]
            with output_path.open("w", newline="", encoding="utf-8") as file:
                writer = csv.writer(file)
                writer.writerow(headers)
                writer.writerows(cursor.fetchall())
            exported.append(output_path)

    return exported


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Executa ETL de pedidos comerciais.")
    parser.add_argument("--input", type=Path, default=Path("data/raw/pedidos_erp.csv"))
    parser.add_argument("--db", type=Path, default=Path("data/processed/pedidos_analytics.sqlite"))
    parser.add_argument("--export-dir", type=Path, default=Path("data/processed"))
    parser.add_argument("--append", action="store_true", help="Atualiza a base sem recriar as tabelas.")
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> None:
    args = parse_args(argv)
    items = read_raw_orders(args.input)
    metrics = load_to_sqlite(items, args.db, replace=not args.append)
    exported = export_report_csvs(args.db, args.export_dir)
    payload = {
        **metrics,
        "exports": [str(path) for path in exported],
    }
    print(json.dumps(payload, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()

