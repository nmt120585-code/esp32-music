
from flask import Flask, request, redirect
import yt_dlp

app = Flask(__name__)

@app.route('/')
def home():
    return "ESP32 Music Server on Render is Running!"

@app.route('/stream')
def stream_music():
    query = request.args.get('q', '')
    if not query:
        return "Thieu ten bai hat", 400

    # Chọn định dạng m4a (AAC) nhẹ và tương thích tốt với ESP32-audioI2S
    ydl_opts = {
        'format': 'bestaudio[ext=m4a]/bestaudio',
        'noplaylist': True,
        'quiet': True
    }
    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f"ytsearch1:{query}", download=False)['entries'][0]
            direct_audio_url = info['url']
            # Chuyển hướng trực tiếp ESP32 tới luồng âm thanh sạch
            return redirect(direct_audio_url, code=302)
    except Exception as e:
        return f"Loi tim nhac: {str(e)}", 500
import os
if __name__ == '__main__':
    port = int(os.environ.get('PORT', 10000))
    app.run(host='0.0.0.0', port=port)
