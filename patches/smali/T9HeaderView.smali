.class public final Lcom/google/android/inputmethod/pinyin/T9HeaderView;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;
.source "T9HeaderView.java"


# instance fields
.field private baseHeight:I


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    .line 13
    invoke-direct {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;-><init>(Landroid/content/Context;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 16
    invoke-direct {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/SoftKeyboardView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 17
    return-void
.end method


# virtual methods
.method setReadingRowHeight(I)V
    .locals 2

    .line 20
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    .line 21
    if-eqz v0, :cond_3

    iget v1, v0, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-gtz v1, :cond_0

    goto :goto_0

    .line 22
    :cond_0
    iget v1, p0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->baseHeight:I

    if-nez v1, :cond_1

    iget v1, v0, Landroid/view/ViewGroup$LayoutParams;->height:I

    iput v1, p0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->baseHeight:I

    .line 23
    :cond_1
    iget v1, p0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->baseHeight:I

    add-int/2addr v1, p1

    .line 24
    iget p1, v0, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq p1, v1, :cond_2

    .line 25
    iput v1, v0, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 26
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 28
    :cond_2
    return-void

    .line 21
    :cond_3
    :goto_0
    return-void
.end method
