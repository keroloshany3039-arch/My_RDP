FROM alpine:latest

# تثبيت واجهة LXDE الخفيفة جداً + متصفح + مدير ملفات + تطبيقات أساسية
RUN apk add --no-cache \
    lxde-common openbox lxpanel pcmanfm lxterminal \
    leafpad xarchiver gpicview \
    xvfb x11vnc novnc websockify \
    chromium dbus-x11 bash curl wget unzip git \
    ttf-dejavu font-noto-arabic

# إعداد كلمة المرور (123456)
RUN mkdir -p ~/.vnc && x11vnc -storepasswd 123456 ~/.vnc/passwd

# ضبط اختصار تشغيل متصفح Chromium بدون مشاكل الصلاحيات
RUN sed -i 's|Exec=chromium-browser|Exec=chromium --no-sandbox --disable-dev-shm-usage --disable-gpu|g' /usr/share/applications/chromium.desktop || true

# سكريبت التشغيل السريع
RUN echo '#!/bin/bash\n\
export DISPLAY=:1\n\
Xvfb :1 -screen 0 1280x720x16 &\n\
sleep 2\n\
dbus-launch --exit-with-session startlxde &\n\
x11vnc -display :1 -rfbauth ~/.vnc/passwd -forever -shared -noxdamage -ncache 10 -rfbport 5901 &\n\
websockify --web=/usr/share/novnc/ 8080 localhost:5901\n\
' > /start.sh && chmod +x /start.sh

EXPOSE 8080
CMD ["/start.sh"]
