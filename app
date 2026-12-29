from flask import Flask, request
import requests
import os

app = Flask(__name__)

@app.route('/')
def home():
    return "ESP32 Music Server is Running!"

@app.route('/stream')
def stream_music():
    query = request.args.get('q', '').strip()
    if not query:
        return "ERROR: Thieu ten bai hat", 400

    # 1. Tìm qua iTunes API (hỗ trợ rất tốt nhạc Việt & quốc tế)
    try:
        r = requests.get("https://apple.com", params={"term": query, "country": "VN", "media": "music", "limit": 1}, timeout=6)
        data = r.json()
        if data.get("results") and len(data["results"]) > 0:
            url = data["results"][0].get("previewUrl", "")
            if url.startswith("http"):
                return url, 200
    except Exception:
        pass

    # 2. Dự phòng qua Deezer API
    try:
        r = requests.get("https://deezer.com", params={"q": query, "limit": 1}, timeout=6)
        data = r.json()
        if data.get("data") and len(data["data"]) > 0:
            url = data["data"][0].get("preview", "")
            if url.startswith("http"):
                return url, 200
    except Exception as e:
        return f"ERROR: {str(e)}", 500

    return "ERROR: Khong tim thay bai hat", 404

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 10000))
    app.run(host='0.0.0.0', port=port)
