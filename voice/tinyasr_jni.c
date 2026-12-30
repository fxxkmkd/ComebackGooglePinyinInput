// tinyASR handles are confined to OfflineAsr's single worker thread.
#include <jni.h>
#include <stdint.h>
#include <stdlib.h>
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

JNIEXPORT jbyteArray JNICALL NATIVE(decode)(JNIEnv *env, jclass cls, jlong handle,
        jshortArray samples, jint count, jboolean traditional) {
    if (!handle || !samples || count < 1 || count > 16000 * 30 ||
            count > (*env)->GetArrayLength(env, samples)) return NULL;
    char error[512];
    tinyasr_file *file = tinyasr_file_new((tinyasr_models *)(intptr_t)handle,
            traditional ? "zh-Hant" : "zh-Hans", 4, error, sizeof error);
    if (!file) return NULL;
    jbyteArray result = NULL;
    char *out = NULL;
    jshort block[2048];
    float pcm[2048];
    for (int i = 0; i < count; i += 2048) {
        int n = count - i > 2048 ? 2048 : count - i;
        (*env)->GetShortArrayRegion(env, samples, i, n, block);
        if ((*env)->ExceptionCheck(env)) goto done;
        for (int j = 0; j < n; ++j) pcm[j] = block[j] / 32768.0f;
        tinyasr_file_push(file, pcm, n);
    }
    // Final silence gives the VAD a tail even if the user releases mid-syllable.
    memset(pcm, 0, sizeof pcm);
    for (int i = 0; i < 3; i++) tinyasr_file_push(file, pcm, 2048);
    tinyasr_file_finish(file);
    size_t len = 0;
    const char *piece;
    while ((piece = tinyasr_file_next(file)) != NULL) {
        size_t bytes = strlen(piece);
        if (bytes > 1024 * 1024 - len - 1) goto done;
        char *buf = realloc(out, len + bytes + 1);
        if (!buf) goto done;
        out = buf;
        memcpy(out + len, piece, bytes);
        len += bytes;
        out[len++] = '\n';
    }
    result = (*env)->NewByteArray(env, (jsize)len);
    if (result && len) (*env)->SetByteArrayRegion(env, result, 0, (jsize)len, (jbyte *)out);
done:
    free(out);
    tinyasr_file_free(file);
    return result;
}
