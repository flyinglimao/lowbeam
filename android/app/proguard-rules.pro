# Shizuku UserService：由 Shizuku 在另一個（shell 身分的）程序裡依類別名稱載入，
# App 內只有 `SubscriberIdService::class.java.name` 這種引用，R8 會把類別本身當成沒用到而移除。
-keep class com.flyinglimao.lowbeam.platform.SubscriberIdService { *; }
