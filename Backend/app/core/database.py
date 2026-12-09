from functools import lru_cache
from supabase import create_client, Client
from app.core.config import get_settings

@lru_cache
def get_supabase_client() -> Client:
    settings = get_settings()
    if not settings.supabase_url or not settings.supabase_key:
        raise RuntimeError("Database configuration unavailable")
    return create_client(settings.supabase_url, settings.supabase_key)


def cronjob_db():
    if get_supabase_client().table("skills").select("*").limit(1).execute():
        return True
    else:
        return False