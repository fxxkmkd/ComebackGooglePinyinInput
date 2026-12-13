.class public final Lcom/google/android/inputmethod/pinyin/IphoneDigitPunctuationCandidates;
.super Ljava/lang/Object;

.method public static build()Lanm;
    .locals 4

    new-instance v0, Lanm;
    invoke-direct {v0}, Lanm;-><init>()V
    const/16 v1, 0x15
    new-array v1, v1, [Ljava/lang/String;
    const/16 v2, 0x0
    const-string v3, ","
    aput-object v3, v1, v2
    const/16 v2, 0x1
    const-string v3, ":"
    aput-object v3, v1, v2
    const/16 v2, 0x2
    const-string v3, "-"
    aput-object v3, v1, v2
    const/16 v2, 0x3
    const-string v3, "/"
    aput-object v3, v1, v2
    const/16 v2, 0x4
    const-string v3, "%"
    aput-object v3, v1, v2
    const/16 v2, 0x5
    const-string v3, "¥"
    aput-object v3, v1, v2
    const/16 v2, 0x6
    const-string v3, "$"
    aput-object v3, v1, v2
    const/16 v2, 0x7
    const-string v3, "@"
    aput-object v3, v1, v2
    const/16 v2, 0x8
    const-string v3, "#"
    aput-object v3, v1, v2
    const/16 v2, 0x9
    const-string v3, "^"
    aput-object v3, v1, v2
    const/16 v2, 0xa
    const-string v3, "+"
    aput-object v3, v1, v2
    const/16 v2, 0xb
    const-string v3, "−"
    aput-object v3, v1, v2
    const/16 v2, 0xc
    const-string v3, "×"
    aput-object v3, v1, v2
    const/16 v2, 0xd
    const-string v3, "÷"
    aput-object v3, v1, v2
    const/16 v2, 0xe
    const-string v3, "="
    aput-object v3, v1, v2
    const/16 v2, 0xf
    const-string v3, "()"
    aput-object v3, v1, v2
    const/16 v2, 0x10
    const-string v3, "°"
    aput-object v3, v1, v2
    const/16 v2, 0x11
    const-string v3, "℃"
    aput-object v3, v1, v2
    const/16 v2, 0x12
    const-string v3, "°F"
    aput-object v3, v1, v2
    const/16 v2, 0x13
    const-string v3, "£"
    aput-object v3, v1, v2
    const/16 v2, 0x14
    const-string v3, "€"
    aput-object v3, v1, v2
    invoke-virtual {v0, v1}, Lanm;->a([Ljava/lang/String;)V
    return-object v0
.end method
