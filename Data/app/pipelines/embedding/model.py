import math, hashlib
from sentence_transformers import SentenceTransformer
from core.config import get_settings
from typing import Optional

_settings = get_settings()
_model: Optional[SentenceTransformer] = None


def _fallback_hash_embedding(text: str) -> list[float]:
    dims = _settings.EMBED_DIMS
    if not text:
        return [0.0] * dims
    vec = [0.0] * dims
    for tok in text.split():
        h = int(hashlib.md5(tok.encode("utf-8")).hexdigest(), 16)
        idx = h % dims
        vec[idx] += ((h % 1000) / 1000.0) - 0.5
    norm = math.sqrt(sum(v * v for v in vec)) or 1.0
    return [v / norm for v in vec]


def get_model() -> Optional[SentenceTransformer]:
    global _model
    if _model is None:
        try:
            _model = SentenceTransformer(_settings.EMBED_MODEL_PATH)
            print(f"[embedding.model] Loaded model from {_settings.EMBED_MODEL_PATH}")
        except Exception as e:
            print(f"[embedding.model] fallback (reason: {e})")
            _model = None
    return _model

def get_embedding(text: str) -> list[float]:
    m = get_model()
    if m is None:
        return _fallback_hash_embedding(text)
    emb = m.encode(
        [text],
        convert_to_numpy=True,
        normalize_embeddings=True
    )[0]
    return emb.tolist()