#!/bin/bash
# 뚜벅아여행가자 10초 광고 통합 스크립트 (편집 범위: 컷, 자막, 크기/비율, 오디오 레벨)
set -e
cd "$(dirname "$0")"
FONT=$(fc-match -f '%{file}' 'Noto Sans CJK KR:style=Bold')
OUT=${1:-../광고_뚜벅아여행가자.mp4}
BGM_START=${BGM_START:-8.3}
W=1280; H=720; FPS=30
SUB="fontfile=$FONT:fontcolor=white:fontsize=46:box=1:boxcolor=0x1E4E9A@0.85:boxborderw=18:x=(w-text_w)/2:y=h-text_h-70"
NORM="scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,fps=$FPS,setsar=1,format=yuv420p"

ffmpeg -v error -y \
  -ss 0.5 -t 2.0 -i ../소재/s01_busstop_v2.mp4 \
  -i ../소재/s02_slopemap_v1.png \
  -ss 6.5 -t 2.4 -i ../소재/s03_walk_v1.mp4 \
  -loop 1 -t 3.0 -i ../소재/s04_logo_v1.png \
  -ss $BGM_START -t 9.8 -i ../소재/bgm_jingle_v1.mp3 \
  -filter_complex "
[0:v]$NORM,drawtext=textfile=자막/t1.txt:$SUB:alpha='min(1,t/0.3)'[v1];
[1:v]scale=2752:1536,zoompan=z='1+0.0008*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=72:s=${W}x${H}:fps=$FPS,setsar=1,format=yuv420p,drawtext=textfile=자막/t2.txt:$SUB[v2];
[2:v]$NORM,drawtext=textfile=자막/t3.txt:$SUB[v3];
[3:v]$NORM,
 drawtext=textfile=자막/t4a.txt:fontfile=$FONT:fontcolor=0x1E4E9A:fontsize=80:x=(w-text_w)/2:y=h*0.735:alpha='min(1,t/0.4)',
 drawtext=textfile=자막/t4b.txt:fontfile=$FONT:fontcolor=0x1E4E9A:fontsize=44:x=(w-text_w)/2:y=h*0.875:alpha='if(lt(t,0.4),0,min(1,(t-0.4)/0.4))'[v4];
[v1][v2][v3][v4]concat=n=4:v=1:a=0[v];
[4:a]afade=t=in:d=0.2,afade=t=out:st=8.9:d=0.9,volume=0.9[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -preset veryfast -crf 18 -c:a aac -b:a 192k -t 9.8 -movflags +faststart "$OUT"
echo "built $OUT"
