import os
import requests
from dotenv import load_dotenv

# 加载环境变量
load_dotenv()
API_KEY = os.getenv("OPENWEATHER_API_KEY")
BASE_URL = "http://api.openweathermap.org/data/2.5/weather"

def get_weather(city: str):
    if not API_KEY:
        return {"error": "OPENWEATHER_API_KEY is not set in .env file"}

    params = {
        "q": city,
        "appid": API_KEY,
        "units": "metric"  # 使用摄氏度
    }

    try:
        response = requests.get(BASE_URL, params=params)
        response.raise_for_status()  # 如果请求失败，抛出异常
        return response.json()
    except requests.exceptions.RequestException as e:
        return {"error": str(e)}
