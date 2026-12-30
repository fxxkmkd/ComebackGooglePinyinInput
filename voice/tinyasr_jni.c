// tinyASR handles are confined to OfflineAsr's single worker thread.
#include <jni.h>
#include <stdint.h>
#include <time.h>
#include <string.h>
#include "tinyasr.h"

#define NATIVE(name) Java_com_google_android_inputmethod_pinyin_voice_OfflineAsr_##name

JNIEXPORT jlong JNICALL NATIVE(load)(JNIEnv *env, jclass cls, jstring asr, jstring vad) {
    const char *a = (*env)->GetStringUTFChars(env, asr, NULL);
    if (!a) return 0;
    const char *v = (*env)->GetStringUTFChars(env, vad, NULL);
    tinyasr_models *model = NULL;
    if (v) {
        char error[512];
        model = tinyasr_load_file(a, v, error, sizeof error);
        (*env)->ReleaseStringUTFChars(env, vad, v);
    }
    (*env)->ReleaseStringUTFChars(env, asr, a);
    if (model) tinyasr_set_threads(model, 2);
    return (jlong)(intptr_t)model;
}

JNIEXPORT void JNICALL NATIVE(unload)(JNIEnv *env, jclass cls, jlong handle) {
    tinyasr_free((tinyasr_models *)(intptr_t)handle);
}

static double monotonic_seconds(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) return 0;
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

JNIEXPORT jlong JNICALL NATIVE(openStream)(JNIEnv *env, jclass cls, jlong handle, jboolean traditional) {
    if (!handle) return 0;
    char error[512];
    tinyasr_session *stream = tinyasr_session_new((tinyasr_models *)(intptr_t)handle,
            traditional ? "zh-Hant" : "zh-Hans", monotonic_seconds, 4, 0, error, sizeof error);
    return (jlong)(intptr_t)stream;
}

// The engine owns the UTF-8 string until the next call on this stream.
static jbyteArray events(JNIEnv *env, const char *json) {
    if (!json) return NULL;
    size_t length = strlen(json);
    if (length > 1024 * 1024) return NULL;
    jbyteArray bytes = (*env)->NewByteArray(env, (jsize)length);
    if (bytes) (*env)->SetByteArrayRegion(env, bytes, 0, (jsize)length, (const jbyte *)json);
    return bytes;
}

JNIEXPORT jbyteArray JNICALL NATIVE(push)(JNIEnv *env, jclass cls, jlong handle,
        jshortArray samples, jint count) {
    if (!handle || !samples || count < 1 || count > 2560 ||
            count > (*env)->GetArrayLength(env, samples)) return NULL;
    jshort block[2560];
    float pcm[2560];
    (*env)->GetShortArrayRegion(env, samples, 0, count, block);
    if ((*env)->ExceptionCheck(env)) return NULL;
    for (int i = 0; i < count; ++i) pcm[i] = block[i] / 32768.0f;
    return events(env, tinyasr_session_push((tinyasr_session *)(intptr_t)handle, pcm, count));
}

JNIEXPORT jbyteArray JNICALL NATIVE(finish)(JNIEnv *env, jclass cls, jlong handle) {
    if (!handle) return NULL;
    return events(env, tinyasr_session_finish((tinyasr_session *)(intptr_t)handle));
}

JNIEXPORT void JNICALL NATIVE(closeStream)(JNIEnv *env, jclass cls, jlong handle) {
    if (handle) tinyasr_session_free((tinyasr_session *)(intptr_t)handle);
}
