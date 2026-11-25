"""ترقية قاعدة البيانات من غير ما نمسح voc.db.

create_all بيعمل الجداول الجديدة بس، ومش بيضيف أعمدة لجدول موجود.
الملف ده بيضيف الأعمدة الناقصة بأوامر ALTER، وبيشتغل كل مرة السيرفر يبدأ
من غير ما يكسر حاجة لو الأعمدة موجودة أصلاً.
"""

from sqlalchemy import inspect, text

from app import models
from app.database import Base, engine

# (الجدول، العمود، تعريفه في SQL)
NEW_COLUMNS = [
    ("feedback", "entity_id", "INTEGER REFERENCES entities(id)"),
    ("feedback", "rating", "INTEGER"),
    ("feedback", "track_code", "VARCHAR(20)"),
    ("users", "role", "VARCHAR(20) NOT NULL DEFAULT 'owner'"),
]


def _columns(table: str) -> set:
    return {c["name"] for c in inspect(engine).get_columns(table)}


def run_migrations() -> None:
    # 1) الجداول الجديدة (entities, user_entities, ticket_events)
    Base.metadata.create_all(bind=engine)

    # 2) الأعمدة الجديدة في الجداول القديمة
    with engine.begin() as conn:
        for table, column, definition in NEW_COLUMNS:
            if column not in _columns(table):
                conn.execute(text(f"ALTER TABLE {table} ADD COLUMN {column} {definition}"))

    # 3) كود متابعة للشكاوى القديمة، وبعده الفهارس
    with engine.begin() as conn:
        taken = {
            r[0]
            for r in conn.execute(
                text("SELECT track_code FROM feedback WHERE track_code IS NOT NULL")
            )
        }
        missing = [
            r[0]
            for r in conn.execute(text("SELECT id FROM feedback WHERE track_code IS NULL"))
        ]
        for fid in missing:
            code = models.new_track_code()
            while code in taken:
                code = models.new_track_code()
            taken.add(code)
            conn.execute(
                text("UPDATE feedback SET track_code = :c WHERE id = :i"),
                {"c": code, "i": fid},
            )
        conn.execute(
            text(
                "CREATE UNIQUE INDEX IF NOT EXISTS ix_feedback_track_code "
                "ON feedback(track_code)"
            )
        )
        conn.execute(
            text("CREATE INDEX IF NOT EXISTS ix_feedback_entity_id ON feedback(entity_id)")
        )
        conn.execute(
            text("CREATE INDEX IF NOT EXISTS ix_feedback_tenant_created ON feedback(tenant_id, created_at)")
        )
        conn.execute(
            text("CREATE INDEX IF NOT EXISTS ix_feedback_tenant_status ON feedback(tenant_id, status)")
        )
