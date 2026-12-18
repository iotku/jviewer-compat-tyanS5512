#include <jni.h>

#define F(ret, name, ...)                                                      \
  JNIEXPORT ret JNICALL Java_com_ami_iusb_FloppyRedir_##name(                  \
      JNIEnv *env, jobject obj, ##__VA_ARGS__)

F(jobjectArray, listFloppyDrives) {
  jclass str = (*env)->FindClass(env, "java/lang/String");
  return (*env)->NewObjectArray(env, 0, str, NULL);
}

F(void, newFloppyReader, jboolean b) {}
F(void, deleteFloppyReader) {}
F(jboolean, openFloppy, jstring path) { return JNI_FALSE; }
F(void, closeFloppy) {}
F(jint, executeFloppySCSICmd, jobject in, jobject out) { return -1; }
F(jstring, getVersion) { return (*env)->NewStringUTF(env, "0"); }
F(jbyte, GetLEDStatus) { return 0; }
