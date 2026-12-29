from flask import Flask, request
import yt_dlp
import os

app = Flask(__name__)

@app.route('/')
def home():
    return "ESP32 Music Server on Render is Running!"

@app.route('/stream')
def stream_music():
    query = request.args.get('q', '')
    if not query:
        return "Thieu ten bai hat", 400

    # Dùng scsearch1 (SoundCloud) trả về link MP3 128kbps cực nhẹ & không bao giờ bị chặn IP
    ydl_opts = {
        'format': 'bestaudio[ext=mp3]/bestaudio',
        'noplaylist': True,
        'quiet': True
    }
    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f"scsearch1:{query}", download=False)['entries'][0]
            return info['url'], 200
    except Exception as e:
        return f"ERROR: {str(e)}", 500

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 10000))
    app.run(host='0.0.0.0', port=port)
