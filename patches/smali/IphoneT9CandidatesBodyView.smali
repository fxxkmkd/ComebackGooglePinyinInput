.class public final Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;
.super Landroid/widget/LinearLayout;
.source "IphoneT9CandidatesBodyView.java"


# static fields
.field private static final LEFT_READING_CANDIDATES:I = 0x7f0f02be

.field private static final PAGEABLE_CANDIDATES:I = 0x7f0f02bd


# instance fields
.field private downEvent:Landroid/view/MotionEvent;

.field private downX:F

.field private downY:F

.field private forwardingSwipe:Z

.field private leftRail:Landroid/view/View;

.field private pageableCandidates:Landroid/view/View;

.field private touchSlop:I

.field private trackingLeftRail:Z


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 30
    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 31
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 25
    invoke-direct {p0, p1, p2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 26
    invoke-static {p1}, Landroid/view/ViewConfiguration;->get(Landroid/content/Context;)Landroid/view/ViewConfiguration;

    move-result-object p1

    invoke-virtual {p1}, Landroid/view/ViewConfiguration;->getScaledTouchSlop()I

    move-result p1

    iput p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->touchSlop:I

    .line 27
    return-void
.end method

.method private beginForwardedSwipe(Landroid/view/MotionEvent;)Z
    .locals 2

    .line 95
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->getWidth()I

    move-result v0

    if-gtz v0, :cond_0

    goto :goto_0

    .line 96
    :cond_0
    invoke-static {p1}, Landroid/view/MotionEvent;->obtain(Landroid/view/MotionEvent;)Landroid/view/MotionEvent;

    move-result-object v0

    .line 97
    const/4 v1, 0x3

    invoke-virtual {v0, v1}, Landroid/view/MotionEvent;->setAction(I)V

    .line 98
    invoke-super {p0, v0}, Landroid/widget/LinearLayout;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    .line 99
    invoke-virtual {v0}, Landroid/view/MotionEvent;->recycle()V

    .line 100
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->forwardingSwipe:Z

    .line 101
    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downEvent:Landroid/view/MotionEvent;

    invoke-direct {p0, v1}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->dispatchToCandidatePager(Landroid/view/MotionEvent;)V

    .line 102
    invoke-direct {p0, p1}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->dispatchToCandidatePager(Landroid/view/MotionEvent;)V

    .line 103
    return v0

    .line 95
    :cond_1
    :goto_0
    const/4 p1, 0x0

    return p1
.end method

.method private clearGesture()V
    .locals 1

    .line 117
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->trackingLeftRail:Z

    .line 118
    iput-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->forwardingSwipe:Z

    .line 119
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downEvent:Landroid/view/MotionEvent;

    if-eqz v0, :cond_0

    .line 120
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downEvent:Landroid/view/MotionEvent;

    invoke-virtual {v0}, Landroid/view/MotionEvent;->recycle()V

    .line 121
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downEvent:Landroid/view/MotionEvent;

    .line 123
    :cond_0
    return-void
.end method

.method private dispatchToCandidatePager(Landroid/view/MotionEvent;)V
    .locals 4

    .line 107
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    if-eqz v0, :cond_1

    if-nez p1, :cond_0

    goto :goto_0

    .line 108
    :cond_0
    invoke-static {p1}, Landroid/view/MotionEvent;->obtain(Landroid/view/MotionEvent;)Landroid/view/MotionEvent;

    move-result-object v0

    .line 109
    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    invoke-virtual {v1}, Landroid/view/View;->getWidth()I

    move-result v1

    int-to-float v1, v1

    const/high16 v2, 0x40000000    # 2.0f

    div-float/2addr v1, v2

    invoke-virtual {p1}, Landroid/view/MotionEvent;->getX()F

    move-result v3

    add-float/2addr v1, v3

    iget v3, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downX:F

    sub-float/2addr v1, v3

    .line 110
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    invoke-virtual {v3}, Landroid/view/View;->getHeight()I

    move-result v3

    int-to-float v3, v3

    div-float/2addr v3, v2

    invoke-virtual {p1}, Landroid/view/MotionEvent;->getY()F

    move-result p1

    add-float/2addr v3, p1

    iget p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downY:F

    sub-float/2addr v3, p1

    .line 111
    invoke-virtual {v0, v1, v3}, Landroid/view/MotionEvent;->setLocation(FF)V

    .line 112
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    invoke-virtual {p1, v0}, Landroid/view/View;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    .line 113
    invoke-virtual {v0}, Landroid/view/MotionEvent;->recycle()V

    .line 114
    return-void

    .line 107
    :cond_1
    :goto_0
    return-void
.end method

.method private isOnLeftRail(FF)Z
    .locals 5

    .line 83
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    invoke-virtual {v0}, Landroid/view/View;->getVisibility()I

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    .line 84
    :cond_0
    const/4 v0, 0x2

    new-array v2, v0, [I

    .line 85
    new-array v0, v0, [I

    .line 86
    invoke-virtual {p0, v2}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->getLocationOnScreen([I)V

    .line 87
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    invoke-virtual {v3, v0}, Landroid/view/View;->getLocationOnScreen([I)V

    .line 88
    aget v3, v0, v1

    aget v4, v2, v1

    sub-int/2addr v3, v4

    int-to-float v3, v3

    .line 89
    const/4 v4, 0x1

    aget v0, v0, v4

    aget v2, v2, v4

    sub-int/2addr v0, v2

    int-to-float v0, v0

    .line 90
    cmpl-float v2, p1, v3

    if-ltz v2, :cond_1

    iget-object v2, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    invoke-virtual {v2}, Landroid/view/View;->getWidth()I

    move-result v2

    int-to-float v2, v2

    add-float/2addr v3, v2

    cmpg-float p1, p1, v3

    if-gez p1, :cond_1

    cmpl-float p1, p2, v0

    if-ltz p1, :cond_1

    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    .line 91
    invoke-virtual {p1}, Landroid/view/View;->getHeight()I

    move-result p1

    int-to-float p1, p1

    add-float/2addr v0, p1

    cmpg-float p1, p2, v0

    if-gez p1, :cond_1

    const/4 v1, 0x1

    goto :goto_0

    :cond_1
    nop

    .line 90
    :goto_0
    return v1

    .line 83
    :cond_2
    :goto_1
    return v1
.end method


# virtual methods
.method public dispatchTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 6

    .line 42
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getActionMasked()I

    move-result v0

    .line 43
    if-nez v0, :cond_1

    .line 44
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->clearGesture()V

    .line 45
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getX()F

    move-result v0

    invoke-virtual {p1}, Landroid/view/MotionEvent;->getY()F

    move-result v1

    invoke-direct {p0, v0, v1}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->isOnLeftRail(FF)Z

    move-result v0

    iput-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->trackingLeftRail:Z

    .line 46
    iget-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->trackingLeftRail:Z

    if-eqz v0, :cond_0

    .line 47
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getX()F

    move-result v0

    iput v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downX:F

    .line 48
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getY()F

    move-result v0

    iput v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downY:F

    .line 49
    invoke-static {p1}, Landroid/view/MotionEvent;->obtain(Landroid/view/MotionEvent;)Landroid/view/MotionEvent;

    move-result-object v0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downEvent:Landroid/view/MotionEvent;

    .line 51
    :cond_0
    invoke-super {p0, p1}, Landroid/widget/LinearLayout;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    move-result p1

    return p1

    .line 54
    :cond_1
    iget-boolean v1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->trackingLeftRail:Z

    if-nez v1, :cond_2

    .line 55
    invoke-super {p0, p1}, Landroid/widget/LinearLayout;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    move-result p1

    return p1

    .line 58
    :cond_2
    const/4 v1, 0x2

    const/4 v2, 0x1

    if-ne v0, v1, :cond_3

    iget-boolean v1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->forwardingSwipe:Z

    if-nez v1, :cond_3

    .line 59
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getX()F

    move-result v1

    iget v3, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downX:F

    sub-float/2addr v1, v3

    .line 60
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getY()F

    move-result v3

    iget v4, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->downY:F

    sub-float/2addr v3, v4

    .line 61
    invoke-static {v1}, Ljava/lang/Math;->abs(F)F

    move-result v4

    iget v5, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->touchSlop:I

    int-to-float v5, v5

    cmpl-float v4, v4, v5

    if-lez v4, :cond_3

    invoke-static {v1}, Ljava/lang/Math;->abs(F)F

    move-result v1

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    cmpl-float v1, v1, v3

    if-lez v1, :cond_3

    .line 62
    invoke-direct {p0, p1}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->beginForwardedSwipe(Landroid/view/MotionEvent;)Z

    move-result v1

    if-eqz v1, :cond_3

    .line 63
    return v2

    .line 67
    :cond_3
    iget-boolean v1, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->forwardingSwipe:Z

    const/4 v3, 0x3

    if-eqz v1, :cond_6

    .line 68
    invoke-direct {p0, p1}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->dispatchToCandidatePager(Landroid/view/MotionEvent;)V

    .line 69
    if-eq v0, v2, :cond_4

    if-ne v0, v3, :cond_5

    .line 70
    :cond_4
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->clearGesture()V

    .line 72
    :cond_5
    return v2

    .line 75
    :cond_6
    invoke-super {p0, p1}, Landroid/widget/LinearLayout;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    move-result p1

    .line 76
    if-eq v0, v2, :cond_7

    if-ne v0, v3, :cond_8

    .line 77
    :cond_7
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->clearGesture()V

    .line 79
    :cond_8
    return p1
.end method

.method protected onFinishInflate()V
    .locals 1

    .line 35
    invoke-super {p0}, Landroid/widget/LinearLayout;->onFinishInflate()V

    .line 36
    const v0, 0x7f0f02be

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->findViewById(I)Landroid/view/View;

    move-result-object v0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->leftRail:Landroid/view/View;

    .line 37
    const v0, 0x7f0f02bd

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->findViewById(I)Landroid/view/View;

    move-result-object v0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/IphoneT9CandidatesBodyView;->pageableCandidates:Landroid/view/View;

    .line 38
    return-void
.end method
