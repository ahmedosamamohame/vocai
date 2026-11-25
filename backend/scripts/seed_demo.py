"""Seed demo tenants + feedback.  Run from the project root:  python -m scripts.seed_demo"""
import json

from app import models
from app.database import SessionLocal
from app.migrate import run_migrations
from app.security import new_api_key, new_public_key
from app.services.analysis import run_analysis

DEMO = [
    {
        "name": "عيادة الأسنان",
        "industry": "عيادة أسنان",
        "categories": "مواعيد, نظافة, تعامل الموظفين, الأسعار, جودة العلاج",
        "feedback": [
            ("حجزت ميعاد الساعة 5 وفضلت مستني ساعة ونص من غير ما حد يعتذر.", "complaint", "app"),
            ("الدكتور شاطر جدا وعمل حشو من غير أي وجع، شكرا ليكم.", "praise", "web"),
            ("سعر تنظيف الأسنان زاد عن المرة اللي فاتت ومحدش قالي.", "complaint", "whatsapp"),
            ("ياريت تضيفوا حجز أونلاين بدل التليفون.", "suggestion", "web"),
            ("الاستقبال ردّ عليا بطريقة مش محترمة وكمان العيادة مش نضيفة.", "complaint", "app"),
            ("أدوات الكشف كانت معقمة والتعامل راقي من أول ما دخلت.", "praise", "app"),
        ],
    },
    {
        "name": "محل الأناقة",
        "industry": "محل ملابس",
        "categories": "مقاسات, شحن, جودة الخامة, أسعار, خدمة العملاء, استرجاع",
        "feedback": [
            ("طلبت جاكيت مقاس L وجالي S، وطلبت أسترجعه وبقالي أسبوع مستني الرد.", "complaint", "app"),
            ("الخامة تحفة والألوان زي الصور بالظبط.", "praise", "web"),
            ("الشحن اتأخر 10 أيام والأوردر لسه ماوصلش.", "complaint", "whatsapp"),
            ("ياريت تعملوا جدول مقاسات واضح في صفحة كل منتج.", "suggestion", "web"),
            ("البنطلون اتبهت لونه من أول غسلة والسعر كان غالي.", "complaint", "app"),
            ("خدمة العملاء ردت في دقايق وغيرتلي المقاس بدون مشاكل.", "praise", "whatsapp"),
        ],
    },
    {
        "name": "مستشفى النور",
        "industry": "مستشفى",
        "categories": "مواعيد, نظافة, أطباء, تمريض, طوارئ, فواتير",
        "feedback": [
            ("استنيت في الطوارئ أكتر من ساعتين وحالة أبويا كانت صعبة.", "complaint", "web"),
            ("الممرضات كانوا محترمين جدا وسهروا على راحة والدتي.", "praise", "app"),
            ("الفاتورة فيها بنود مش عارف جت منين ومحدش وضحلي.", "complaint", "app"),
            ("ياريت تعملوا تطبيق نشوف منه نتايج التحاليل.", "suggestion", "web"),
            ("الغرفة كانت مش نضيفة والحمام فيه ريحة وحشة.", "complaint", "whatsapp"),
            ("الدكتور شرحلي الحالة بالتفصيل وطمنّي جدا.", "praise", "app"),
        ],
    },
    {
        "name": "مطعم الذوق",
        "industry": "مطعم",
        "categories": "جودة الأكل, التوصيل, الأسعار, النظافة, الخدمة",
        "feedback": [
            ("الأوردر وصل بعد ساعة وربع والأكل كان بارد.", "complaint", "app"),
            ("البيتزا من أحلى ما أكلت، والعجينة مظبوطة.", "praise", "web"),
            ("لقيت شعرة في الطبق والويتر ماعتذرش.", "complaint", "whatsapp"),
            ("ياريت تضيفوا أطباق نباتية في المنيو.", "suggestion", "web"),
            ("الأسعار زادت جامد والكميات قلت.", "complaint", "app"),
            ("المكان نضيف والخدمة سريعة والموظفين بشوشين.", "praise", "web"),
        ],
    },
    {
        "name": "شركة نت سريع",
        "industry": "شركة إنترنت وخدمة عملاء",
        "categories": "سرعة الإنترنت, الفواتير, الدعم الفني, الباقات, الصيانة",
        "feedback": [
            ("النت بيفصل كل شوية بقاله 3 أيام ومحدش جه يصلحه.", "complaint", "app"),
            ("فني الصيانة جه في ميعاده وحل المشكلة في نص ساعة.", "praise", "whatsapp"),
            ("اتخصمت مني فاتورتين على نفس الشهر.", "complaint", "web"),
            ("ياريت تعملوا باقة أرخص للاستخدام الخفيف.", "suggestion", "web"),
            ("كلمت الدعم الفني 4 مرات وكل مرة يقولولي هيتصلوا بيا وماحدش بيتصل.", "complaint", "app"),
            ("السرعة بعد التحديث أحسن بكتير، شكرا.", "praise", "app"),
        ],
    },
]


# الكيانات لكل نشاط، والكيان والتقييم لكل رأي (بنفس ترتيب قائمة feedback فوق)
EXTRA = {
    "عيادة الأسنان": {
        "entities": [
            ("branch", "فرع المعادي"),
            ("branch", "فرع التجمع"),
            ("doctor", "د. أحمد"),
        ],
        "feedback": [
            ("فرع المعادي", 2),
            ("د. أحمد", 5),
            ("فرع التجمع", 2),
            (None, 4),
            ("فرع المعادي", 1),
            ("فرع التجمع", 5),
        ],
    },
    "محل الأناقة": {
        "entities": [
            ("branch", "فرع سيتي ستارز"),
            ("branch", "المتجر الأونلاين"),
            ("product", "جاكيت شتوي"),
            ("product", "بنطلون جينز"),
        ],
        "feedback": [
            ("جاكيت شتوي", 1),
            ("جاكيت شتوي", 5),
            ("المتجر الأونلاين", 1),
            ("المتجر الأونلاين", 4),
            ("بنطلون جينز", 2),
            ("فرع سيتي ستارز", 5),
        ],
    },
    "مستشفى النور": {
        "entities": [
            ("department", "قسم الطوارئ"),
            ("department", "قسم التمريض"),
            ("department", "الحسابات والفواتير"),
            ("department", "قسم الإقامة"),
        ],
        "feedback": [
            ("قسم الطوارئ", 1),
            ("قسم التمريض", 5),
            ("الحسابات والفواتير", 2),
            (None, 4),
            ("قسم الإقامة", 1),
            ("قسم الطوارئ", 5),
        ],
    },
    "مطعم الذوق": {
        "entities": [
            ("branch", "فرع الدقي"),
            ("branch", "فرع مدينة نصر"),
            ("department", "خدمة التوصيل"),
        ],
        "feedback": [
            ("خدمة التوصيل", 1),
            ("فرع الدقي", 5),
            ("فرع مدينة نصر", 1),
            (None, 4),
            ("فرع الدقي", 2),
            ("فرع مدينة نصر", 5),
        ],
    },
    "شركة نت سريع": {
        "entities": [
            ("department", "الدعم الفني"),
            ("department", "الصيانة"),
            ("department", "الفواتير"),
        ],
        "feedback": [
            ("الصيانة", 1),
            ("الصيانة", 5),
            ("الفواتير", 1),
            (None, 4),
            ("الدعم الفني", 1),
            (None, 5),
        ],
    },
}


def ensure_entities(db, tenant):
    have = {e.name for e in db.query(models.Entity).filter_by(tenant_id=tenant.id)}
    for etype, name in EXTRA[tenant.name]["entities"]:
        if name not in have:
            db.add(models.Entity(tenant_id=tenant.id, type=etype, name=name))
    db.commit()
    return {
        e.name: e for e in db.query(models.Entity).filter_by(tenant_id=tenant.id)
    }


def add_demo_ticket(db, tenant):
    fb = (
        db.query(models.Feedback)
        .filter_by(tenant_id=tenant.id, type="complaint")
        .order_by(models.Feedback.id)
        .first()
    )
    if not fb or fb.events:
        return
    fb.status = "in_progress"
    fb.assigned_to = "مدير الفرع"
    db.add_all(
        [
            models.TicketEvent(
                feedback_id=fb.id, kind="assign", new_value="مدير الفرع", author="demo"
            ),
            models.TicketEvent(
                feedback_id=fb.id,
                kind="status",
                old_value="new",
                new_value="in_progress",
                author="demo",
            ),
            models.TicketEvent(
                feedback_id=fb.id,
                kind="note",
                text="تم التواصل مع العميل وجاري مراجعة الموضوع.",
                is_public=False,
                author="demo",
            ),
            models.TicketEvent(
                feedback_id=fb.id,
                kind="note",
                text="استلمنا شكواك ونراجعها الآن.",
                is_public=True,
                author="demo",
            ),
        ]
    )
    db.commit()


def get_or_create_tenant(db, data):
    tenant = db.query(models.Tenant).filter_by(name=data["name"]).first()
    if tenant:
        return tenant
    tenant = models.Tenant(
        name=data["name"],
        industry=data["industry"],
        categories=data["categories"],
        language="ar",
        api_key=new_api_key(),
        public_key=new_public_key(),
    )
    db.add(tenant)
    db.commit()
    db.refresh(tenant)
    return tenant


def main():
    run_migrations()
    db = SessionLocal()
    keys = {}
    for data in DEMO:
        tenant = get_or_create_tenant(db, data)
        entities = ensure_entities(db, tenant)
        keys[tenant.name] = {
            "api_key": tenant.api_key,
            "public_key": tenant.public_key,
            "entities": {
                name: {"type": e.type, "code": e.code} for name, e in entities.items()
            },
        }
        existing = {
            f.text: f for f in db.query(models.Feedback).filter_by(tenant_id=tenant.id)
        }
        extras = EXTRA[data["name"]]["feedback"]
        for index, (text, ftype, channel) in enumerate(data["feedback"]):
            entity_name, rating = extras[index]
            entity = entities.get(entity_name) if entity_name else None
            old = existing.get(text)
            if old:
                if old.entity_id is None and entity:
                    old.entity_id = entity.id
                if old.rating is None:
                    old.rating = rating
                db.commit()
                continue
            fb = models.Feedback(
                tenant_id=tenant.id,
                text=text,
                type=ftype,
                channel=channel,
                entity_id=entity.id if entity else None,
                rating=rating,
            )
            db.add(fb)
            db.commit()
            db.refresh(fb)
            run_analysis(db, fb, tenant)
            print(tenant.name, "|", fb.analysis.status, "|", text[:30])
        add_demo_ticket(db, tenant)
    db.close()
    print("\ndone - demo keys (shown once, not saved to disk):")
    print(json.dumps(keys, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
