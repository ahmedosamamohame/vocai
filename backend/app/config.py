from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    GEMINI_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-2.5-flash"
    GEMINI_FALLBACK_MODELS: str = "gemini-3.1-flash-lite,gemini-2.5-flash-lite"
    GEMINI_TIMEOUT_SECONDS: int = 20
    ADMIN_KEY: str = ""
    JWT_SECRET: str = ""
    JWT_DAYS: int = 7
    DAILY_ANALYSIS_LIMIT: int = 200
    AI_DAILY_CALLS: int = 300
    CORS_ORIGINS: str = "http://localhost:3000,http://localhost:8080"
    TELEGRAM_BOT_TOKEN: str = ""
    TELEGRAM_CHAT_ID: str = ""
    CRON_KEY: str = ""
    SPIKE_MIN_COUNT: int = 3
    SPIKE_FACTOR: float = 2.0
    DEDUPE_MINUTES: int = 10
    # لو True: الأنشطة اللي ما ربطتش Telegram إشعاراتها تروح لـ TELEGRAM_CHAT_ID
    # (للتجربة المحلية بس - في الإنتاج سيبه False عشان بيانات العملاء ماتتسربش)
    TELEGRAM_FALLBACK_TO_OWNER: bool = False
    EMBEDDING_MODEL: str = "gemini-embedding-001"
    EMBEDDING_DIM: int = 768
    DATABASE_URL: str = "sqlite:///./voc.db"
    TIMEZONE: str = "Africa/Cairo"
    # عدد الـproxies الموثوقة قدام التطبيق (0 = مفيش proxy)
    TRUSTED_PROXY_HOPS: int = 0
    PUBLIC_RATE_PER_MIN: int = 8
    PUBLIC_RATE_PER_HOUR: int = 60
    PUBLIC_ANALYSIS_WAIT_SECONDS: int = 8
    API_ANALYSIS_WAIT_SECONDS: int = 25
    # كل كام دقيقة يعيد تحليل الآراء المعلّقة (0 = متوقف)
    RETRY_PENDING_MINUTES: int = 5

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
