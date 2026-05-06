from __future__ import annotations

import sqlite3
import shutil
import unittest
from pathlib import Path

from fluxo_etl.run_pipeline import export_report_csvs, load_to_sqlite, read_raw_orders


CSV_HEADER = (
    "pedido_id,item_seq,data_pedido,cliente_id,cliente_nome,cidade,uf,"
    "produto_id,produto_nome,categoria,quantidade,preco_unitario,"
    "desconto_percentual,status,origem_sistema\n"
)


class PipelineTests(unittest.TestCase):
    def setUp(self) -> None:
        scratch_root = Path(__file__).resolve().parents[1] / "data" / "processed" / "test_work"
        self.workdir = scratch_root / self._testMethodName
        if self.workdir.exists():
            shutil.rmtree(self.workdir)
        self.workdir.mkdir(parents=True, exist_ok=True)

    def tearDown(self) -> None:
        shutil.rmtree(self.workdir, ignore_errors=True)

    def write_csv(self, directory: Path, rows: list[str]) -> Path:
        input_path = directory / "pedidos.csv"
        input_path.write_text(CSV_HEADER + "".join(rows), encoding="utf-8")
        return input_path

    def test_loads_orders_and_exports_reports(self) -> None:
        input_path = self.write_csv(
            self.workdir,
            [
                "1,1,2026-01-05,10,Cliente A,Fortaleza,CE,501,Produto A,Software,2,100.00,10,FATURADO,ERP_SIMULADO\n",
                "1,2,2026-01-05,10,Cliente A,Fortaleza,CE,502,Produto B,Dados,1,300.00,0,FATURADO,ERP_SIMULADO\n",
            ],
        )
        items = read_raw_orders(input_path)
        db_path = self.workdir / "hub.sqlite"
        metrics = load_to_sqlite(items, db_path)
        exports = export_report_csvs(db_path, self.workdir / "exports")

        self.assertEqual(metrics["itens_pedido"], 2)
        self.assertEqual(metrics["clientes"], 1)
        self.assertEqual(metrics["produtos"], 2)
        self.assertEqual(metrics["valor_liquido_total"], 480.0)
        self.assertTrue((self.workdir / "exports" / "resumo_mensal.csv").exists())
        self.assertEqual(len(exports), 4)

        with sqlite3.connect(db_path) as conn:
            total = conn.execute("SELECT ROUND(SUM(valor_liquido), 2) FROM fato_pedidos").fetchone()[0]
        self.assertEqual(total, 480.0)

    def test_rejects_duplicate_order_items(self) -> None:
        input_path = self.write_csv(
            self.workdir,
            [
                "1,1,2026-01-05,10,Cliente A,Fortaleza,CE,501,Produto A,Software,2,100.00,0,FATURADO,ERP_SIMULADO\n",
                "1,1,2026-01-05,10,Cliente A,Fortaleza,CE,501,Produto A,Software,2,100.00,0,FATURADO,ERP_SIMULADO\n",
            ],
        )

        with self.assertRaisesRegex(ValueError, "duplicado"):
            read_raw_orders(input_path)

    def test_rejects_invalid_status(self) -> None:
        input_path = self.write_csv(
            self.workdir,
            [
                "1,1,2026-01-05,10,Cliente A,Fortaleza,CE,501,Produto A,Software,2,100.00,0,INDEFINIDO,ERP_SIMULADO\n",
            ],
        )

        with self.assertRaisesRegex(ValueError, "status invalido"):
            read_raw_orders(input_path)


if __name__ == "__main__":
    unittest.main()
