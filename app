from flask import Flask, request
import requests
import os

app = Flask(__name__)

@app.route('/')
def home():
    return "ESP32 Music Server is Running Fast!"

@app.route('/stream')
def stream_music():
    query = request.args.get('q', '').strip()
    if not query:
        return "ERROR: Thieu ten bai hat", 400

    # 1. Tìm kiếm nhanh qua API của Deezer (trả về link MP3 trực tiếp < 0.5 giây)
    try:
        r = requests.get("https://deezer.com", params={"q": query, "limit": 1}, timeout=5)
        data = r.json()
        if data.get("data") and len(data["data"]) > 0:
            mp3_url = data["data"][0].get("preview", "")
            if mp3_url.startswith("http"):
                return mp3_url, 200
    except Exception:
        pass

    # 2. Dự phòng tìm qua API của Apple iTunes (trả về link M4A trực tiếp)
    try:
        r = requests.get("https://apple.com", params={"term": query, "media": "music", "limit": 1}, timeout=5)
        data = r.json()
        if data.get("results") and len(data["results"]) > 0:
            m4a_url = data["results"][0].get("previewUrl", "")
            if m4a_url.startswith("http"):
                return m4a_url, 200
    except Exception as e:
        return f"ERROR: {str(e)}", 500

    return "ERROR: Khong tim thay bai hat nay", 404

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 10000))
    app.run(host='0.0.0.0', port=port)
