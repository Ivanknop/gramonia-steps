# Reglas de R8 para el APK de release (Flutter suma este archivo solo).

# WorkManager (LeerPasosWorker) crea su base de datos Room por reflexión.
# La regla que trae Room guarda la clase pero no su constructor, y el R8 en
# modo completo lo borra: la app se cerraba al abrir (1.4.1,
# NoSuchMethodException: WorkDatabase_Impl.<init>).
-keep class * extends androidx.room.RoomDatabase { <init>(); }

# Los workers también se crean por reflexión (con Context y WorkerParameters).
-keep class * extends androidx.work.ListenableWorker {
    <init>(android.content.Context, androidx.work.WorkerParameters);
}
