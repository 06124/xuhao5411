"""
WeatherBoard 极简版
内置 18 个欧洲城市，启动即显示未来 5 天平均气温
"""
import os
import time
from datetime import datetime
from typing import List, Dict

import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import logging
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")


API_KEY = os.getenv("OPENWEATHER_API_KEY") or "demo"

# 内置 18 个欧洲城市
DEFAULT_CITIES_ZH = [
    "马德里", "华沙", "里加", "瓦莱塔", "哥本哈根", "塔林", "维亚纳",
    "巴黎", "罗马", "伦敦", "安道尔城", "雅典", "奥斯陆", "伯尔尼",
    "都柏林", "里斯本", "安卡拉", "柏林", "赫尔辛基"
]

CITIES: List[Dict] = []

# ----------------- 模型 -----------------
class CityAdd(BaseModel):
    name: str

class CityOut(BaseModel):
    id: int
    name_zh: str
    name_en: str
    country_zh: str
    country_en: str
    forecast: List[dict]

# ----------------- FastAPI -----------------
app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ----------------- 工具函数 -----------------
async def geocode_city(name: str) -> dict:
    url = f"https://api.openweathermap.org/geo/1.0/direct?q={name}&limit=1&appid={API_KEY}"
    async with httpx.AsyncClient() as client:
        r = await client.get(url, timeout=10)
    if r.status_code != 200 or not r.json():
        raise HTTPException(status_code=404, detail="城市不存在")
    return r.json()[0]

# ----------------- 路由 -----------------
@app.get("/api/cities", response_model=List[CityOut])
async def list_cities():
    if not CITIES:
        for name_zh in DEFAULT_CITIES_ZH:
            try:
                geo = await geocode_city(name_zh)
                lat, lon, name_en, country_en = geo["lat"], geo["lon"], geo["name"], geo["country"]
                country_zh = {
                    "ES": "西班牙", "PL": "波兰", "LV": "拉脱维亚", "MT": "马耳他",
                    "DK": "丹麦", "EE": "爱沙尼亚", "AT": "奥地利", "FR": "法国",
                    "IT": "意大利", "GB": "英国", "AD": "安道尔", "GR": "希腊",
                    "NO": "挪威", "CH": "瑞士", "IE": "爱尔兰", "PT": "葡萄牙",
                    "TR": "土耳其", "DE": "德国", "FI": "芬兰"
                }.get(country_en, country_en)

                url = f"https://api.openweathermap.org/data/2.5/forecast?lat={lat}&lon={lon}&appid={API_KEY}&units=metric"
                async with httpx.AsyncClient() as client:
                    r = await client.get(url, timeout=10)
                data = r.json()
                daily = {}
                for item in data["list"]:
                    day = datetime.utcfromtimestamp(item["dt"]).strftime("%m-%d")
                    daily.setdefault(day, []).append(item["main"]["temp"])
                forecast = [
                    {"date": d, "temp_avg": round(sum(temps) / len(temps), 1)}
                    for d, temps in list(daily.items())[:5]
                ]
                CITIES.append({
                    "id": int(time.time()),
                    "name_zh": name_zh,
                    "name_en": name_en,
                    "country_zh": country_zh,
                    "country_en": country_en,
                    "forecast": forecast,
                })
            except Exception:
                continue  # 忽略失败城市
    return CITIES
