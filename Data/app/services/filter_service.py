from datetime import datetime, timedelta, timezone
from difflib import ndiff
from typing import List, Dict, Any
from contracts.raw_filtered import RawFilteredMessage
from adapters.db import get_session
from utils.es import get_es
from models import FilterResult

KST = timezone(timedelta(hours=9))


def save_filter_results(raw: RawFilteredMessage, decision: Dict[str, Any], rule_name: str = "no_meaning"):
    #DB에 필터링 결과 저장

    with get_session() as session:
        filter_entry = FilterResult(
            chat_room_id=raw.room_id,
            message_id=raw.message_id,
            stage="ml",
            action=decision["status"].upper(),   # "PASS" / "DROP"
            rule_name=decision.get("label") or rule_name,
            score=decision.get("score", 0.0),
            created_at=datetime.now(timezone.utc),
            trace_id=raw.trace_id,
        )
        session.add(filter_entry)
        session.commit()


def _as_list(x) -> List[str]:
    if x is None:
        return []
    if isinstance(x, list):
        return [str(i) for i in x if str(i).strip()]
    s = str(x).strip()
    return [s] if s else []


def save_to_es(raw: RawFilteredMessage, decision: Dict[str, Any]) -> None:
    # ES에 filtered_words_details 또는 drop_logs 기반으로 '드롭된 부분' 저장

    es = get_es()
    docs: List[Dict[str, Any]] = []
    now = datetime.now(KST).isoformat()  # 한국시간 ISO8601

    # 1) auto 모드: filtered_words_details
    words = getattr(raw, "filtered_words_details", [[], []])[0]
    labels = getattr(raw, "filtered_words_details", [[], []])[1]

    if words and labels:
        for w, l in zip(words, labels):
            docs.append({
                "trace_id": raw.trace_id,
                "user_id": raw.user_id,
                "dropped_text": w,
                "reason_type": l,
                "created_at": now,
            })

    # 2) pass 모드: decision.drop_logs
    else:
        logs = getattr(decision, "drop_logs", [])
        if isinstance(logs, list) and len(logs) > 0:
            for log in logs:
                dropped_list = _as_list(log.get("text") or log.get("원문") or log.get("dropped_text"))
                if not dropped_list:
                    continue
                reason = log.get("label") or decision.get("라벨")
                for dropped in dropped_list:
                    docs.append({
                        "trace_id": raw.trace_id,
                        "user_id": raw.user_id,
                        "dropped_text": dropped,
                        "reason_type": reason,
                        "created_at": now,
                    })

    # 3) ES 색인
    for doc in docs:
        es.index(index="filter-logs", document=doc)
