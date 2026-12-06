# Zingo Rider — Delivery partner app (Flutter UI/UX demo) — Developed by Israr

Rider app, UI/UX only (backend not connected).
Animated splash, video onboarding, phone login + OTP, 5-step rider signup
(personal info, vehicle picker, document upload with live states, payout bank,
review), approval screen with confetti, unique ARC DOCK bottom bar with a big
GO/ONLINE power button, live heat-map home (busy zones, moving riders, SOS),
online radar card, incoming order request (15s countdown ring, payout, route,
slide to accept / decline), active trip (turn-by-turn banner, moving scooter,
pickup checklist + order code, customer note, PIN / photo handover, report issue,
in-app call + chat with quick replies), trip complete (earnings breakdown, rate
customer, confetti), earnings (balance, cash out sheet, today/week/month chart,
quests, shifts booking, payouts), trip history (search, filters, trip detail),
profile (level, acceptance/completion rings, leaderboard, documents, vehicle,
ratings & compliments, refer a rider, rider academy, help + FAQ, safety center,
settings, about, logout), notifications.

## UPDATE to v1.1 (Termux) — new fonts, real map, fixed scooter, smooth transitions
    cd ~ && rm -rf ~/.zr && mkdir -p ~/.zr && unzip -o "$(ls -t ~/storage/downloads/Zingo_Rider*.zip | head -1)" -d ~/.zr && mkdir -p ~/zingo-rider && cd ~/zingo-rider && rm -rf lib assets tools .github pubspec.yaml && cp -r ~/.zr/zingo_rider/. . && git config --global http.postBuffer 524288000 && ( [ -d .git ] || ( git init -b main && gh repo create zingo-rider --public --source=. ) ) ; git add -A && git commit -m "v1.1 international redesign" && git push -u origin main

Then build + download:
    cd ~/zingo-rider && sleep 8; R=$(gh run list -L 1 --json databaseId -q '.[0].databaseId') && gh run watch $R --exit-status && rm -rf ~/storage/downloads/zingo_rider_apk && gh run download $R -n app-apk -D ~/storage/downloads/zingo_rider_apk

## First time (Termux)
    cd ~ && rm -rf ~/zingo-rider ~/.zr && mkdir -p ~/.zr
    Z=$(ls -t ~/storage/downloads/Zingo_Rider*.zip | head -1) && unzip -o "$Z" -d ~/.zr
    cp -r ~/.zr/zingo_rider ~/zingo-rider && cd ~/zingo-rider
    git init -b main && git add -A && git commit -m "Zingo rider v1"
    gh repo create zingo-rider --public --source=. --push

## Build + download APK
    cd ~/zingo-rider && sleep 8; R=$(gh run list -L 1 --json databaseId -q '.[0].databaseId') && gh run watch $R --exit-status && rm -rf ~/storage/downloads/zingo_rider_apk && gh run download $R -n app-apk -D ~/storage/downloads/zingo_rider_apk

APK: Download/zingo_rider_apk/app-release.apk

## If the build fails (error lines)
    cd ~/zingo-rider && gh run view $(gh run list -L 1 --json databaseId -q '.[0].databaseId') --log-failed | grep -i "error" | head -30
