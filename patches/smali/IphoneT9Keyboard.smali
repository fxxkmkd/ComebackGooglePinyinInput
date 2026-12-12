.class public final Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;
.source "IphoneT9Keyboard.java"


# static fields
.field private static final READING_HOLDER:I = 0x7f0f02b9


# instance fields
.field private readingCandidates:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/google/android/apps/inputmethod/libs/framework/core/Candidate;",
            ">;"
        }
    .end annotation
.end field

.field private readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;-><init>()V

    return-void
.end method


# virtual methods
.method protected a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 2

    .line 31
    iget-object v0, p1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;->a:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    sget-object v1, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->HEADER:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    if-ne v0, v1, :cond_1

    .line 32
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->clearCandidates()V

    .line 33
    :cond_0
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    .line 35
    :cond_1
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    .line 36
    return-void
.end method

.method public a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V
    .locals 1

    .line 21
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->a(Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;)V

    .line 22
    iget-object p2, p2, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef;->a:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    sget-object v0, Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;->HEADER:Lcom/google/android/apps/inputmethod/libs/framework/core/metadata/KeyboardViewDef$Type;

    if-ne p2, v0, :cond_0

    .line 23
    nop

    .line 24
    const p2, 0x7f0f02b9

    invoke-virtual {p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    .line 25
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    iget-object p2, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingCandidates:Ljava/util/List;

    invoke-virtual {p1, p2}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I

    .line 27
    :cond_0
    return-void
.end method

.method public onDeactivate()V
    .locals 1

    .line 61
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingCandidates:Ljava/util/List;

    .line 62
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->clearCandidates()V

    .line 63
    :cond_0
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->onDeactivate()V

    .line 64
    return-void
.end method

.method public setComposingText(Ljava/lang/CharSequence;)Z
    .locals 1

    .line 50
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getVisibility()I

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 55
    :cond_0
    const/4 p1, 0x0

    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->setComposingText(Ljava/lang/CharSequence;)Z

    .line 56
    const/4 p1, 0x1

    return p1

    .line 51
    :cond_1
    :goto_0
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->setComposingText(Ljava/lang/CharSequence;)Z

    move-result p1

    return p1
.end method

.method public setReadingTextCandidates(Ljava/util/List;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/google/android/apps/inputmethod/libs/framework/core/Candidate;",
            ">;)V"
        }
    .end annotation

    .line 41
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->setReadingTextCandidates(Ljava/util/List;)V

    .line 42
    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingCandidates:Ljava/util/List;

    .line 43
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9Keyboard;->readingHolder:Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;

    invoke-virtual {v0, p1}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I

    move-result p1

    if-lez p1, :cond_0

    .line 44
    const/4 p1, 0x0

    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/PrimeKeyboard;->setComposingText(Ljava/lang/CharSequence;)Z

    .line 46
    :cond_0
    return-void
.end method
