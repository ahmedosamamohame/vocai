"""Account-level operations: deleting feedback and tenant data."""

from sqlalchemy.orm import Session

from app import models


def _delete_feedback_rows(db: Session, feedback_ids: list) -> None:
    if not feedback_ids:
        return
    links = (
        db.query(models.ProblemLink)
        .filter(models.ProblemLink.feedback_id.in_(feedback_ids))
        .all()
    )
    problem_ids = {link.problem_id for link in links}
    for link in links:
        db.delete(link)
    db.query(models.FeedbackEmbedding).filter(
        models.FeedbackEmbedding.feedback_id.in_(feedback_ids)
    ).delete(synchronize_session=False)
    db.query(models.Analysis).filter(
        models.Analysis.feedback_id.in_(feedback_ids)
    ).delete(synchronize_session=False)
    db.query(models.Feedback).filter(models.Feedback.id.in_(feedback_ids)).delete(
        synchronize_session=False
    )
    db.flush()
    # حدّث عدّاد المشاكل المتأثرة وامسح اللي فضيت
    for pid in problem_ids:
        left = db.query(models.ProblemLink).filter_by(problem_id=pid).count()
        problem = db.get(models.Problem, pid)
        if not problem:
            continue
        if left == 0:
            db.delete(problem)
        else:
            problem.count = left


def delete_feedback(db: Session, fb: models.Feedback) -> None:
    _delete_feedback_rows(db, [fb.id])
    db.commit()


def delete_tenant(db: Session, tenant: models.Tenant) -> None:
    ids = [r[0] for r in db.query(models.Feedback.id).filter_by(tenant_id=tenant.id)]
    for i in range(0, len(ids), 500):
        _delete_feedback_rows(db, ids[i : i + 500])
    db.query(models.Problem).filter_by(tenant_id=tenant.id).delete(
        synchronize_session=False
    )
    db.query(models.User).filter_by(tenant_id=tenant.id).delete(
        synchronize_session=False
    )
    db.query(models.Tenant).filter_by(id=tenant.id).delete(synchronize_session=False)
    db.commit()
