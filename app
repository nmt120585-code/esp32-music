from flask import Flask, request
import yt_dlp
import os

app = Flask(__name__)

@app.route('/')
def home():
    return "ESP32 Music Server on Render is Running!"

@app.route('/stream')
def stream_music():
    query = request.args.get('q', '').strip()
    if not query:
        return "ERROR: Thieu ten bai hat", 400

    # Chỉ lấy giao thức http/https trực tiếp (loại bỏ m3u8/hls mà ESP32 khó đọc)
    ydl_opts = {
        'format': 'bestaudio[protocol^=http][ext=mp3]/bestaudio[protocol^=http][ext=m4a]/bestaudio[protocol^=http]',
        'noplaylist': True,
        'quiet': True,
        'no_warnings': True
    }

    # Thử tìm lần lượt trên SoundCloud (scsearch1) và YouTube (ytsearch1)
    for prefix in ['scsearch1:', 'ytsearch1:']:
        try:
            with yt_dlp.YoutubeDL(ydl_opts) as ydl:
                res = ydl.extract_info(f"{prefix}{query}", download=False)
                if res and 'entries' in res and len(res['entries']) > 0:
                    url = res['entries'][0].get('url', '')
                    if url.startswith('http'):
                        return url, 200
        except Exception as e:
            last_err = str(e)
            continue

    return f"ERROR: Khong tim thay ({last_err[:60]})", 404

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 10000))
    app.run(host='0.0.0.0', port=port)
