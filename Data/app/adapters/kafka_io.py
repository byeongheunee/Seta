import os
import json
from typing import Any, Dict, Iterable, List, Optional, Tuple
from confluent_kafka import Consumer, Producer, KafkaException

KAFKA_BOOTSTRAP = os.getenv("KAFKA_BOOTSTRAP_SERVERS", "3.35.206.91:29092")

def make_producer(bootstrap: Optional[str] = None) -> Producer:
    return Producer({"bootstrap.servers": bootstrap or KAFKA_BOOTSTRAP})

def make_consumer(
    topics: Iterable[str],
    group_id: str,
    bootstrap: Optional[str] = None,
    enable_autocommit: bool = True,
    auto_offset_reset: str = "earliest",
    extra_config: Optional[Dict[str, Any]] = None,
) -> Consumer:
    cfg = {
        "bootstrap.servers": bootstrap or KAFKA_BOOTSTRAP,
        "group.id": group_id,
        "auto.offset.reset": auto_offset_reset,
        "enable.auto.commit": enable_autocommit,
    }
    if extra_config:
        cfg.update(extra_config)
    c = Consumer(cfg)
    c.subscribe(list(topics))
    return c

def publish(
    producer: Producer,
    topic: str,
    key: Optional[str] = None,
    value: Optional[Dict[str, Any]] = None,
    headers: Optional[List[Tuple[str, bytes]]] = None,
) -> None:
    payload = json.dumps(value or {}, ensure_ascii=False).encode("utf-8")
    try:
        producer.produce(
            topic,
            key=(key.encode() if isinstance(key, str) else key),
            value=payload,
            headers=headers,
        )
        producer.flush(1.0)
    except BufferError:
        producer.poll(0)
        producer.produce(
            topic,
            key=(key.encode() if isinstance(key, str) else key),
            value=payload,
            headers=headers,
        )
        producer.flush(1.0)
    except KafkaException as e:
        raise e

def read_headers(msg) -> Dict[str, bytes]:
    hdrs = {}
    if msg is not None and msg.headers():
        for k, v in msg.headers():
            if k is not None:
                hdrs[k] = v
    return hdrs
