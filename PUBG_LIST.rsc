# ==============================================================================
# Project: Smart PUBG Master Controller (Priority QoS + Recursive Failover)
# Author: Ammar Al-Sharabi | Khubraa IT Solutions (مؤسسة خبراء لتقنية المعلومات)
# GitHub: https://github.com/ka543
# Compatibility: RouterOS v6 & v7 (Auto-Detect)
# ==============================================================================

# === [1] لوحة تحكم المهندس (عدّل هذه القيم فقط قبل التشغيل) ===
:local EnablePriority true             ;# true = تفعيل الأولوية (رقم 4) في Simple Queues | false = إيقاف
:local TotalLineSpeed "100M/25M"       ;# السقف الكلي لسرعة الخط (Download/Upload) عند تفعيل الأولوية

:local EnableRouting false             ;# true = توجيه ببجي عبر خط محدد مع حماية الانقطاع | false = إيقاف
:local TargetGateway "192.168.1.1%in1" ;# بوابة الخط الأساسي المخصص لببجي
:local BackupGateway "192.168.1.1%in2" ;# بوابة الخط الاحتياطي (يعمل تلقائياً عند انقطاع الأساسي أو انتهاء رصيده)
:local CheckIP "9.9.9.9"               ;# عنوان خارجي لفحص وجود إنترنت ورصيد فعلي (تجنب 1.1.1.1 إذا كان مستخدماً في PCC)

# ==============================================================================
# التنفيذ التلقائي الذكي (لا تعدّل أي شيء أسفل هذا السطر)
# ==============================================================================
:local Tag "By Khubraa for it - Smart PUBG"
:local isV7 false
:if ([:pick [/system resource get version] 0 1] = "7") do={ :set isV7 true }

:log info "$Tag: Starting deployment on RouterOS v$[/system resource get version]..."

# 1. تنظيف أي إعدادات قديمة لنفس الحزمة لمنع التكرار أو التعارض
/ip firewall mangle remove [find comment~"$Tag"]
/ip route remove [find comment~"$Tag"]
/queue simple remove [find comment~"$Tag"]
/system scheduler remove [find name="Run_PUBG_Updater"]
/system script remove [find name="PUBG_Auto_Updater"]
:if ($isV7) do={
    :do { /routing table remove [find name="PUBG_ROUTE"] } on-error={}
}

# 2. زرع القائمة الأساسية النظيفة مع الاحتفاظ بأسماء النطاقات الأصلية (محمية ضد التكرار)
/ip firewall address-list
:local SeedData {
    {"43.153.253.176"; "wetest - android.crashsight.wetest.net"};
    {"129.226.1.68"; "wetest - android.perfsight.wetest.net"};
    {"43.134.159.201"; "wetest - android.perfsight.wetest.net"};
    {"129.226.3.250"; "igamecj - ig-us-sdkapi.igamecj.com"};
    {"49.51.130.93"; "proximabeta - cloud.gsdk.proximabeta.com"};
    {"49.51.129.54"; "proximabeta - cloud.gsdk.proximabeta.com"};
    {"101.32.143.250"; "igamecj - ig-us-notice.igamecj.com"};
    {"49.51.130.11"; "igamecj - web.gcloud.igamecj.com"};
    {"162.62.83.55"; "igamecj - gvoice-config.igamecj.com"};
    {"43.154.193.176"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"124.156.138.32"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.159.195.92"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"124.156.115.112"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"129.226.188.247"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.128.37.68"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.135.18.149"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"119.28.17.87"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"119.28.19.161"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.154.82.234"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.129.24.251"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.129.95.227"; "gcloudcs - hn.voice.gcloudcs.com"};
    {"43.134.173.205"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"43.163.108.151"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"119.28.111.214"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"129.226.155.66"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"150.109.95.159"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"129.226.157.232"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"43.134.29.213"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"43.133.47.7"; "gcloudcs - qos.hk.gcloudcs.com"};
    {"101.33.48.209"; "pubg - api.club.gpubgm.com"};
    {"43.152.29.15"; "pubg - club-gpubgm.lmtlego.sched.apdcdn.com"};
    {"43.152.137.18"; "pubg - club-gpubgm.lmtlego.sched.apdcdn.com"};
    {"43.152.28.34"; "pubg - club-gpubgm.lmtlego.sched.apdcdn.com"};
    {"43.174.251.61"; "igamecj - pay.igamecj.com.eo.dnse1.com"};
    {"43.169.32.67"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"43.129.139.116"; "tencent - ins-c8fgummt.ias.tencent-cloud.net"};
    {"43.129.153.120"; "tencent - ins-c8fgummt.ias.tencent-cloud.net"};
    {"41.90.131.86"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"54.255.217.177"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.77.194.13"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"47.131.147.215"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"3.0.9.108"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"18.138.184.35"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.169.229.65"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"3.1.13.148"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.255.78.159"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"119.147.179.152"; "tencent - ins-9fciednc.ias.tencent-cloud.net"};
    {"14.22.7.140"; "tencent - ins-9fciednc.ias.tencent-cloud.net"};
    {"14.22.7.199"; "tencent - ins-9fciednc.ias.tencent-cloud.net"};
    {"43.173.140.6"; "tencent - lb-667xxlk2.clb.sg-tencentclb.cloud"};
    {"43.130.171.130"; "tencent - lb-lht4d7xz.clb.use-tencentclb.cloud"};
    {"43.159.190.230"; "tencent - lb-ircrwwxe.clb.usw-tencentclb.com"};
    {"43.130.30.252"; "tencent - na-siliconvalley.tencentscf.com"};
    {"43.130.8.65"; "tencent - na-siliconvalley.tencentscf.com"};
    {"43.159.234.10"; "tencent - ins-xo5qkg9j.ias.tencent-cloud.net"};
    {"43.129.115.113"; "tencent - ins-xo5qkg9j.ias.tencent-cloud.net"};
    {"152.136.6.104"; "tencent - lb-qys0uifh.clb.bj-tencentclb.com"};
    {"119.28.230.190"; "tencent - time1.cloud.tencent.com"};
    {"18.140.18.190"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"18.136.135.142"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.169.155.146"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"3.0.167.187"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"13.228.12.88"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"18.139.138.161"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"18.139.203.201"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"43.152.186.225"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"13.229.7.185"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"13.215.64.69"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.77.16.96"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"43.158.121.158"; "tencent - lb-3rzlogh2.clb.de-tencentclb.net"};
    {"47.130.9.209"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"43.153.232.44"; "qcloud - sgp-only.cos.ap-singapore.myqcloud.com"};
    {"43.153.232.47"; "qcloud - sgp-only.cos.ap-singapore.myqcloud.com"};
    {"101.32.255.32"; "tencent - lb-pg2zw2mi.clb.sg-tencentclb.com"};
    {"43.169.34.67"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"43.130.4.81"; "tencent - lb-84jkqp0a.clb.usw-tencentclb.net"};
    {"43.159.188.26"; "tencent - lb-kj6j453m.clb.usw-tencentclb.net"};
    {"43.173.191.14"; "tencent - lb-qkhd8xdw.clb.sg-tencentclb.cloud"};
    {"121.4.25.47"; "tencent - lb-2is69ifh.clb.ap-shanghai.tencentclb.com"};
    {"43.169.35.67"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"43.174.224.24"; "igamecj - ig-us-notice.igamecj.com.eo.dnse1.com"};
    {"43.163.52.33"; "igamecj - intlsdk.igamecj.com"};
    {"162.14.17.29"; "pubg - grpc.club.gpubgm.com"};
    {"49.51.134.54"; "igamecj - euspeed.igamecj.com"};
    {"49.51.136.156"; "igamecj - euspeed.igamecj.com"};
    {"49.51.153.65"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.132.110"; "gcloudcs - de.voice.gcloudcs.com"};
    {"162.62.53.93"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.155.13"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.143.73"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.143.45"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.153.41"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.143.51"; "gcloudcs - de.voice.gcloudcs.com"};
    {"162.62.53.235"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.150.100"; "gcloudcs - de.voice.gcloudcs.com"};
    {"162.62.53.45"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.142.191"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.155.48"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.142.167"; "gcloudcs - de.voice.gcloudcs.com"};
    {"49.51.143.62"; "gcloudcs - de.voice.gcloudcs.com"};
    {"43.135.106.117"; "tencent - ins-r11an2dm.ias.tencent-cloud.net"};
    {"43.135.106.184"; "tencent - ins-r11an2dm.ias.tencent-cloud.net"};
    {"43.135.106.42"; "tencent - ins-fxeato0h.ias.tencent-cloud.net"};
    {"43.135.106.212"; "tencent - ins-fxeato0h.ias.tencent-cloud.net"};
    {"43.132.12.170"; "igamecj - cloudctrl.igamecj.com"};
    {"43.152.186.131"; "pubg - club-gpubgm.lmtlego.sched.apdcdn.com"};
    {"14.18.202.184"; "tencent - ins-8bzcv1fb.ias.tencent-cloud.net"};
    {"14.18.202.195"; "tencent - ins-8bzcv1fb.ias.tencent-cloud.net"};
    {"14.18.202.245"; "tencent - ins-8bzcv1fb.ias.tencent-cloud.net"};
    {"14.18.202.208"; "tencent - ins-8bzcv1fb.ias.tencent-cloud.net"};
    {"43.174.218.78"; "pubg - napubgm-broker.2zicwe5yt7z6.eo.dnse1.com"};
    {"129.226.106.225"; "tencent - ins-diu1q33u.ias.tencent-cloud.net"};
    {"129.226.102.234"; "tencent - ins-diu1q33u.ias.tencent-cloud.net"};
    {"43.163.179.217"; "tencent - ins-omkbrc02.ias.tencent-cloud.net"};
    {"43.163.164.185"; "tencent - ins-omkbrc02.ias.tencent-cloud.net"};
    {"43.155.124.51"; "tencent - ins-bxwzcpd8.ias.tencent-cloud.net"};
    {"43.129.2.77"; "tencent - ins-bxwzcpd8.ias.tencent-cloud.net"};
    {"119.28.229.113"; "proximabeta - cloud.gsdk.proximabeta.com"};
    {"129.226.14.100"; "igamecj - mgl.public.igamecj.com"};
    {"119.28.141.193"; "igamecj - mgl.public.igamecj.com"};
    {"43.163.45.251"; "tencent - lb-8hl3xve6.clb.sg-tencentclb.net"};
    {"43.163.44.176"; "tencent - lb-2nijnc3o.clb.sg-tencentclb.net"};
    {"129.226.106.18"; "tencent - ins-ryzwhfd8.ias.tencent-cloud.net"};
    {"43.157.126.14"; "tencent - lb-277xrs78.clb.de-tencentclb.cloud"};
    {"43.174.178.28"; "igamecj - pay.igamecj.com.eo.dnse1.com"};
    {"43.175.227.182"; "pubg - napubgm-broker.2zicwe5yt7z6.eo.dnse1.com"};
    {"43.175.226.182"; "pubg - napubgm-broker.2zicwe5yt7z6.eo.dnse1.com"};
    {"101.32.138.99"; "igamecj - mgl.lobby.igamecj.com"};
    {"101.32.112.196"; "igamecj - mgl.lobby.igamecj.com"};
    {"101.32.112.160"; "igamecj - mgl.lobby.igamecj.com"};
    {"101.32.112.226"; "igamecj - mgl.lobby.igamecj.com"};
    {"101.32.112.114"; "igamecj - mgl.lobby.igamecj.com"};
    {"101.32.138.89"; "igamecj - mgl.lobby.igamecj.com"};
    {"3.1.152.187"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.77.110.251"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"121.14.76.247"; "tencent - ins-609loygs.ias.tencent-cloud.net"};
    {"121.14.76.43"; "tencent - ins-609loygs.ias.tencent-cloud.net"};
    {"121.14.78.51"; "tencent - ins-609loygs.ias.tencent-cloud.net"};
    {"43.169.36.67"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"161.120.165.237"; "qcloud - sgp.file.myqcloud.com"};
    {"101.32.105.193"; "qcloud - sgp.file.myqcloud.com"};
    {"43.153.232.152"; "qcloud - sgp.file.myqcloud.com"};
    {"101.32.105.195"; "qcloud - sgp.file.myqcloud.com"};
    {"161.120.165.69"; "qcloud - sgp.file.myqcloud.com"};
    {"43.153.232.151"; "qcloud - sgp.file.myqcloud.com"};
    {"129.226.2.110"; "qcloud - picsgp.myqcloud.com"};
    {"129.226.1.139"; "qcloud - picsgp.myqcloud.com"};
    {"129.226.2.63"; "igamecj - log.igamecj.com"};
    {"170.106.159.3"; "igamecj - naspeed.igamecj.com"};
    {"49.51.180.215"; "igamecj - naspeed.igamecj.com"};
    {"43.163.58.184"; "tencent - lb-izq3td62.clb.sg-tencentclb.net"};
    {"43.129.152.150"; "tencent - ins-you7s0em.ias.tencent-cloud.net"};
    {"43.163.181.171"; "tencent - ins-you7s0em.ias.tencent-cloud.net"};
    {"13.215.196.78"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"129.226.103.123"; "tencent - ins-u4xprfqu.ias.tencent-cloud.net"};
    {"129.226.106.210"; "tencent - ins-u4xprfqu.ias.tencent-cloud.net"};
    {"170.106.49.62"; "tencent - lb-k25w1e4b.clb.use-tencentclb.cloud"};
    {"101.32.110.240"; "tencent - lb-mamnc7j4.clb.sg-tencentclb.cloud"};
    {"43.157.30.184"; "gcloudcs - ru.voice.gcloudcs.com"};
    {"162.62.54.163"; "gcloudcs - ru.voice.gcloudcs.com"};
    {"162.62.118.134"; "gcloudcs - ru.voice.gcloudcs.com"};
    {"52.220.5.135"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.254.79.92"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"47.131.36.28"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"18.139.127.225"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"129.226.2.13"; "tencent - lb-36iqm5t6.clb.ap-singapore.tencentclb.com"};
    {"170.106.156.63"; "tencent - lb-8fv19fw6.clb.na-siliconvalley.tencentclb.com"};
    {"43.159.166.119"; "tencent - lb-rfmcp1w4.clb.usw-tencentclb.com"};
    {"23.90.183.194"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.153.238.188"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"161.120.168.185"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"161.120.169.176"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"161.120.168.83"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"161.120.164.175"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"43.153.238.13"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"43.153.238.250"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"43.153.238.215"; "tencent - imsdk-sgp.msf.tencent-cloud.com"};
    {"43.159.233.104"; "tencent - trtc.time.tencent-cloud.com"};
    {"129.226.106.95"; "tencent - default-query.trtc.tencent-cloud.com"};
    {"43.129.152.251"; "tencent - default-query.trtc.tencent-cloud.com"};
    {"124.156.190.67"; "tencent - default-query.trtc.tencent-cloud.com"};
    {"162.62.115.131"; "tencent - imsdk-ger.msf.tencent-cloud.com"};
    {"162.62.14.225"; "tencent - imsdk-ger.msf.tencent-cloud.com"};
    {"162.62.14.120"; "tencent - imsdk-ger.msf.tencent-cloud.com"};
    {"162.62.115.48"; "tencent - imsdk-ger.msf.tencent-cloud.com"};
    {"101.33.48.57"; "wetest - ios.crashsight.wetest.net"};
    {"43.153.234.68"; "wetest - ios.perfsight.wetest.net"};
    {"109.244.129.219"; "tencent - inland-sdklog.trtc.tencent-cloud.com"};
    {"1.12.92.140"; "tencent - inland-sdklog.trtc.tencent-cloud.com"};
    {"106.55.91.136"; "tencent - inland-sdklog.trtc.tencent-cloud.com"};
    {"114.132.115.6"; "tencent - inland-sdklog.trtc.tencent-cloud.com"};
    {"159.75.57.7"; "qcloud - gz.file.myqcloud.com"};
    {"159.75.57.118"; "qcloud - gz.file.myqcloud.com"};
    {"43.135.106.18"; "qcloud - events.im.qcloud.com"};
    {"43.135.106.170"; "qcloud - events.im.qcloud.com"};
    {"43.153.236.245"; "tencent - ins-ykyvt4ha.ias.tencent-cloud.net"};
    {"43.156.222.15"; "tencent - ins-ykyvt4ha.ias.tencent-cloud.net"};
    {"43.174.196.128"; "pubg - pubgm.yzfchat.com.eo.dnse4.com"};
    {"43.163.56.48"; "tencent - lb-d7aqc138.clb.sg-tencentclb.net"};
    {"43.163.59.2"; "tencent - lb-kmoqnfm2.clb.sg-tencentclb.net"};
    {"43.169.33.67"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"52.76.80.21"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"47.131.178.14"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.251.70.219"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.77.98.154"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.220.208.52"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"54.255.76.237"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"81.69.166.245"; "tencent - lb-an4869uz.clb.ap-shanghai.tencentclb.com"};
    {"52.220.219.109"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.220.97.200"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"13.250.185.59"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.76.74.17"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"52.76.15.125"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"56.10.200.146"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"13.251.91.176"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"52.77.54.159"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"54.179.158.117"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"52.220.239.217"; "pubg - sgp-browser-heytapmobile.elb.amazonaws.com"};
    {"43.152.32.139"; "qq.com - www.qq.com.eo.dnse2.com"};
    {"13.228.120.240"; "pubg - sgp-sticker-oppomobile.elb.amazonaws.com"};
    {"52.221.95.159"; "pubg - sgp-sticker-oppomobile.elb.amazonaws.com"};
    {"43.175.211.165"; "pubg - napubgm-broker.2zicwe5yt7z6.eo.dnse1.com"};
    {"43.128.254.170"; "tencent - ap-tokyo.cls.tencentcs.com"};
    {"47.131.61.172"; "pubg - sgp-mdp-pubgw.ap-southeast-1.elb.amazonaws.com"};
    {"43.164.64.241"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.164.83.90"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.164.74.110"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.164.65.230"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.156.86.124"; "tencent - ins-e0e4ep3k.ias.tencent-cloud.net"};
    {"101.33.46.172"; "tencent - ins-e0e4ep3k.ias.tencent-cloud.net"};
    {"41.226.52.237"; "tencent - accelerator-v1.tencent-cloud-gslb.com"};
    {"43.132.105.206"; "qcloud - hk.file.myqcloud.com"};
    {"129.226.79.135"; "tencent - lb-20b8j60y.clb.hk-tencentclb.net"};
    {"43.158.112.41"; "qcloud - ger.file.myqcloud.com"};
    {"43.158.112.114"; "qcloud - ger.file.myqcloud.com"};
    {"43.158.72.220"; "qcloud - events.im.qcloud.com"};
    {"43.131.21.10"; "qcloud - events.im.qcloud.com"};
    {"180.163.210.30"; "qq.com - dispatcher.3g.qq.com"};
    {"129.226.107.80"; "tencent - ins-d94v3bvj.ias.tencent-cloud.net"};
    {"129.226.106.211"; "tencent - ins-d94v3bvj.ias.tencent-cloud.net"};
    {"119.147.190.111"; "tencent - ins-yzy59esb.ias.tencent-cloud.net"};
    {"183.60.225.124"; "tencent - ins-yzy59esb.ias.tencent-cloud.net"};
    {"183.60.225.125"; "tencent - ins-yzy59esb.ias.tencent-cloud.net"};
    {"183.47.104.112"; "tencent - ins-yzy59esb.ias.tencent-cloud.net"};
    {"120.53.95.215"; "qcloud - 69fa5d2bc0b86c0b-cl2.qcloudwzgj.com"}
}
:foreach item in=$SeedData do={
    :do { add list=PUBG_LIST address=($item->0) comment="By Khubraa for it | $($item->1)" } on-error={}
}

# 3. تحسين تتبع اتصالات UDP لثبات جلسات ستارلينك
/ip firewall connection tracking set udp-timeout=10s udp-stream-timeout=1m

# 4. بناء قواعد Mangle بالترتيب الهندسي الدقيق (فوق قواعد دمج PCC)
/ip firewall mangle
:local anchorRule [:pick [find] 0]
:local hasAnchor ([:len $anchorRule] > 0)

# أ. اصطياد سيرفرات المباريات (UDP) تلقائياً
:if ($hasAnchor) do={
    add chain=prerouting protocol=udp dst-port=7000-9000,10000-20000,17500 \
        dst-address-list=!PUBG_LIST action=add-dst-to-address-list \
        address-list=PUBG_LIST address-list-timeout=12:00:00 place-before=$anchorRule \
        comment="$Tag - 1. Dynamic Match Capture"
} else={
    add chain=prerouting protocol=udp dst-port=7000-9000,10000-20000,17500 \
        dst-address-list=!PUBG_LIST action=add-dst-to-address-list \
        address-list=PUBG_LIST address-list-timeout=12:00:00 \
        comment="$Tag - 1. Dynamic Match Capture"
}

# ب. قواعد الأولوية (تُوضع قبل قاعدة التوجيه لكي تعمل معاً في نفس الوقت)
:if ($EnablePriority) do={
    :if ($hasAnchor) do={
        add chain=prerouting dst-address-list=PUBG_LIST action=mark-connection \
            new-connection-mark=PUBG_CONN passthrough=yes place-before=$anchorRule \
            comment="$Tag - 2. Mark Conn Dst"
        add chain=prerouting src-address-list=PUBG_LIST action=mark-connection \
            new-connection-mark=PUBG_CONN passthrough=yes place-before=$anchorRule \
            comment="$Tag - 3. Mark Conn Src"
        add chain=prerouting connection-mark=PUBG_CONN action=mark-packet \
            new-packet-mark=PUBG_PKT passthrough=yes place-before=$anchorRule \
            comment="$Tag - 4. Mark Packet"
    } else={
        add chain=prerouting dst-address-list=PUBG_LIST action=mark-connection \
            new-connection-mark=PUBG_CONN passthrough=yes \
            comment="$Tag - 2. Mark Conn Dst"
        add chain=prerouting src-address-list=PUBG_LIST action=mark-connection \
            new-connection-mark=PUBG_CONN passthrough=yes \
            comment="$Tag - 3. Mark Conn Src"
        add chain=prerouting connection-mark=PUBG_CONN action=mark-packet \
            new-packet-mark=PUBG_PKT passthrough=yes \
            comment="$Tag - 4. Mark Packet"
    }

    /queue simple
    add name="0_PUBG_GLOBAL_PARENT" target="" max-limit=$TotalLineSpeed \
        queue=default-small/default-small comment="$Tag - Parent Queue"
    add name="1_PUBG_PRIORITY_4" target="" parent="0_PUBG_GLOBAL_PARENT" \
        packet-marks=PUBG_PKT priority=4/4 max-limit=$TotalLineSpeed \
        queue=default-small/default-small comment="$Tag - Priority 4 Child"

    :local topQ [:pick [find] 0]
    :if ($topQ != [find name="0_PUBG_GLOBAL_PARENT"]) do={
        move [find name="0_PUBG_GLOBAL_PARENT"] $topQ
    }
    :local secondQ [:pick [find] 1]
    :if ($secondQ != [find name="1_PUBG_PRIORITY_4"]) do={
        move [find name="1_PUBG_PRIORITY_4"] $secondQ
    }
    :log info "$Tag: Simple Queue Priority 4 activated."
}

# ج. قواعد التوجيه مع الحماية الذكية (Recursive Failover ضد الانقطاع وانتهاء الرصيد)
:if ($EnableRouting) do={
    /ip route
    add dst-address="$CheckIP/32" gateway=$TargetGateway scope=10 target-scope=10 comment="$Tag - Net Check"

    :if ($isV7) do={
        /routing table add name=PUBG_ROUTE fib
        add dst-address=0.0.0.0/0 gateway=$CheckIP routing-table=PUBG_ROUTE target-scope=11 check-gateway=ping distance=1 comment="$Tag - Primary Route"
        add dst-address=0.0.0.0/0 gateway=$BackupGateway routing-table=PUBG_ROUTE distance=2 comment="$Tag - Backup Failover"
    } else={
        add dst-address=0.0.0.0/0 gateway=$CheckIP routing-mark=PUBG_ROUTE target-scope=11 check-gateway=ping distance=1 comment="$Tag - Primary Route"
        add dst-address=0.0.0.0/0 gateway=$BackupGateway routing-mark=PUBG_ROUTE distance=2 comment="$Tag - Backup Failover"
    }

    /ip firewall mangle
    :if ($hasAnchor) do={
        add chain=prerouting dst-address-list=PUBG_LIST action=mark-routing \
            new-routing-mark=PUBG_ROUTE passthrough=no place-before=$anchorRule \
            comment="$Tag - 5. Route to Target Line"
    } else={
        add chain=prerouting dst-address-list=PUBG_LIST action=mark-routing \
            new-routing-mark=PUBG_ROUTE passthrough=no \
            comment="$Tag - 5. Route to Target Line"
    }
    :log info "$Tag: Policy Routing with Recursive Failover activated."
}

# 5. سكربت الصيانة الدورية المستمرة (إعادة ترتيب الطوابير + تحديث قائمة PUBG_LIST بنفس التنسيق)
/system script add name="PUBG_Auto_Updater" source={
    /queue simple {
        :local qParent [find name="0_PUBG_GLOBAL_PARENT"]
        :local qChild [find name="1_PUBG_PRIORITY_4"]
        :if ([:len $qParent] > 0) do={
            :local firstItem [:pick [find] 0]
            :if ($firstItem != $qParent) do={ move $qParent $firstItem }
        }
        :if ([:len $qChild] > 0) do={
            :local secondItem [:pick [find] 1]
            :if ($secondItem != $qChild) do={ move $qChild $secondItem }
        }
    }

    :local Keywords {"pubg"; "igamecj"; "proximabeta"; "tencent"; "gcloudcs"; "qcloud"; "myqcloud"; "wetest"; "krafton"; "lightspeed"; "levelinfinite"}
    :local v7 false
    :if ([:pick [/system resource get version] 0 1] = "7") do={ :set v7 true }
    /ip dns cache all {
        :foreach i in=[find where (type="A")] do={
            :local dName [get $i name]
            :local ipA ""
            :if ($v7) do={ :set ipA [get $i address] } else={ :set ipA [get $i data] }
            :if ([:len $ipA] > 0 && $ipA != "127.0.0.1" && $ipA != "0.0.0.1") do={
                :foreach kw in=$Keywords do={
                    :if ($dName ~ $kw) do={
                        :do { /ip firewall address-list add list=PUBG_LIST address=$ipA comment="By Khubraa for it | $kw - $dName" timeout=24:00:00 } on-error={}
                    }
                }
            }
        }
    }
}
/system scheduler add name="Run_PUBG_Updater" interval=00:02:00 on-event="PUBG_Auto_Updater"

:log info "$Tag: All configurations applied successfully!"