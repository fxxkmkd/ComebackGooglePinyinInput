.class public final Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;
.source "HorizontalReadingTextCandidateHolderView.java"


# static fields
.field private static final LABEL_ID:I = 0x7f0f0183

.field private static final MIN_KEY_DP:I = 0x34


# instance fields
.field private final config:Landroid/view/ViewConfiguration;

.field private downX:F

.field private dragging:Z

.field private final fling:Landroid/widget/OverScroller;

.field private lastX:F

.field private velocity:Landroid/view/VelocityTracker;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 33
    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 34
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 37
    invoke-direct {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 38
    invoke-static {p1}, Landroid/view/ViewConfiguration;->get(Landroid/content/Context;)Landroid/view/ViewConfiguration;

    move-result-object p2

    iput-object p2, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->config:Landroid/view/ViewConfiguration;

    .line 39
    new-instance p2, Landroid/widget/OverScroller;

    invoke-direct {p2, p1}, Landroid/widget/OverScroller;-><init>(Landroid/content/Context;)V

    iput-object p2, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    .line 40
    const/4 p1, 0x0

    invoke-virtual {p0, p1}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setLayoutDirection(I)V

    .line 41
    return-void
.end method

.method private candidateLayout()Landroid/widget/LinearLayout;
    .locals 3

    .line 231
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildCount()I

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return-object v1

    .line 232
    :cond_0
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    .line 233
    instance-of v2, v0, Landroid/widget/LinearLayout;

    if-eqz v2, :cond_1

    move-object v1, v0

    check-cast v1, Landroid/widget/LinearLayout;

    :cond_1
    return-object v1
.end method

.method private releaseVelocity()V
    .locals 1

    .line 204
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    invoke-virtual {v0}, Landroid/view/VelocityTracker;->recycle()V

    .line 205
    :cond_0
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    .line 206
    return-void
.end method

.method private resetPosition()V
    .locals 2

    .line 141
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/OverScroller;->forceFinished(Z)V

    .line 142
    const/4 v0, 0x0

    invoke-virtual {p0, v0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->scrollTo(II)V

    .line 143
    return-void
.end method

.method private setHorizontalCandidateLayout()V
    .locals 2

    .line 224
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 225
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getOrientation()I

    move-result v1

    if-eqz v1, :cond_0

    .line 226
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 228
    :cond_0
    return-void
.end method

.method private updateHeaderHeight()V
    .locals 3

    .line 77
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    .line 78
    :goto_0
    instance-of v1, v0, Landroid/view/View;

    if-eqz v1, :cond_2

    .line 79
    instance-of v1, v0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;

    if-eqz v1, :cond_1

    .line 80
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v1

    .line 81
    check-cast v0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;

    .line 82
    const/4 v2, 0x0

    if-eqz v1, :cond_0

    iget v1, v1, Landroid/view/ViewGroup$LayoutParams;->height:I

    invoke-static {v2, v1}, Ljava/lang/Math;->max(II)I

    move-result v2

    .line 81
    :cond_0
    invoke-virtual {v0, v2}, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->setReadingRowHeight(I)V

    .line 83
    return-void

    .line 85
    :cond_1
    invoke-interface {v0}, Landroid/view/ViewParent;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    goto :goto_0

    .line 87
    :cond_2
    return-void
.end method


# virtual methods
.method public clearCandidates()V
    .locals 1

    .line 62
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->resetPosition()V

    .line 63
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->clearCandidates()V

    .line 66
    const/4 v0, 0x4

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 67
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 68
    return-void
.end method

.method public computeScroll()V
    .locals 2

    .line 210
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    invoke-virtual {v0}, Landroid/widget/OverScroller;->computeScrollOffset()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 211
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    invoke-virtual {v0}, Landroid/widget/OverScroller;->getCurrX()I

    move-result v0

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->scrollTo(II)V

    .line 212
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->postInvalidateOnAnimation()V

    .line 214
    :cond_0
    return-void
.end method

.method public dispatchTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 14

    .line 158
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getActionMasked()I

    move-result v0

    .line 159
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getX()F

    move-result v1

    .line 160
    const/4 v2, 0x1

    if-nez v0, :cond_1

    .line 161
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    invoke-virtual {v3}, Landroid/widget/OverScroller;->isFinished()Z

    move-result v3

    xor-int/2addr v3, v2

    iput-boolean v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    .line 162
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    invoke-virtual {v3, v2}, Landroid/widget/OverScroller;->forceFinished(Z)V

    .line 163
    iput v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->lastX:F

    iput v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->downX:F

    .line 164
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    if-nez v3, :cond_0

    invoke-static {}, Landroid/view/VelocityTracker;->obtain()Landroid/view/VelocityTracker;

    move-result-object v3

    iput-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    .line 165
    :cond_0
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    invoke-virtual {v3}, Landroid/view/VelocityTracker;->clear()V

    .line 167
    :cond_1
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    if-eqz v3, :cond_2

    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    invoke-virtual {v3, p1}, Landroid/view/VelocityTracker;->addMovement(Landroid/view/MotionEvent;)V

    .line 168
    :cond_2
    const/4 v3, 0x5

    if-ne v0, v3, :cond_3

    .line 169
    iput-boolean v2, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    .line 170
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->releaseVelocity()V

    .line 172
    :cond_3
    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    const/4 v4, 0x0

    if-eqz v3, :cond_6

    const/4 v3, 0x2

    if-eq v0, v3, :cond_4

    if-ne v0, v2, :cond_6

    .line 173
    :cond_4
    iget-boolean v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    if-nez v3, :cond_5

    iget v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->downX:F

    sub-float v3, v1, v3

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    iget-object v5, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->config:Landroid/view/ViewConfiguration;

    invoke-virtual {v5}, Landroid/view/ViewConfiguration;->getScaledTouchSlop()I

    move-result v5

    int-to-float v5, v5

    cmpl-float v3, v3, v5

    if-lez v3, :cond_5

    .line 174
    iput-boolean v2, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    .line 176
    :cond_5
    iget-boolean v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    if-eqz v3, :cond_6

    .line 178
    iget v3, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->lastX:F

    sub-float/2addr v3, v1

    invoke-static {v3}, Ljava/lang/Math;->round(F)I

    move-result v3

    invoke-virtual {p0, v3, v4}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->scrollBy(II)V

    .line 179
    iput v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->lastX:F

    .line 182
    :cond_6
    iget-boolean v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    if-eqz v1, :cond_7

    if-eqz v0, :cond_7

    .line 184
    invoke-static {}, Lcom/google/android/inputmethod/pinyin/ScrollTouchCompat;->markScrolling()V

    .line 186
    :cond_7
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    move-result p1

    .line 187
    if-eq v0, v2, :cond_8

    const/4 v1, 0x3

    if-ne v0, v1, :cond_a

    .line 188
    :cond_8
    iget-boolean v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    if-eqz v1, :cond_9

    if-ne v0, v2, :cond_9

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    if-eqz v0, :cond_9

    .line 189
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->config:Landroid/view/ViewConfiguration;

    invoke-virtual {v1}, Landroid/view/ViewConfiguration;->getScaledMaximumFlingVelocity()I

    move-result v1

    int-to-float v1, v1

    const/16 v2, 0x3e8

    invoke-virtual {v0, v2, v1}, Landroid/view/VelocityTracker;->computeCurrentVelocity(IF)V

    .line 190
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->velocity:Landroid/view/VelocityTracker;

    invoke-virtual {v0}, Landroid/view/VelocityTracker;->getXVelocity()F

    move-result v0

    neg-float v0, v0

    invoke-static {v0}, Ljava/lang/Math;->round(F)I

    move-result v8

    .line 191
    invoke-virtual {p0, v4}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/View;->getWidth()I

    move-result v0

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getWidth()I

    move-result v1

    sub-int v11, v0, v1

    .line 192
    if-lez v11, :cond_9

    invoke-static {v8}, Ljava/lang/Math;->abs(I)I

    move-result v0

    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->config:Landroid/view/ViewConfiguration;

    invoke-virtual {v1}, Landroid/view/ViewConfiguration;->getScaledMinimumFlingVelocity()I

    move-result v1

    if-lt v0, v1, :cond_9

    .line 193
    iget-object v5, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->fling:Landroid/widget/OverScroller;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getScrollX()I

    move-result v6

    const/4 v12, 0x0

    const/4 v13, 0x0

    const/4 v7, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    invoke-virtual/range {v5 .. v13}, Landroid/widget/OverScroller;->fling(IIIIIIII)V

    .line 194
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->postInvalidateOnAnimation()V

    .line 197
    :cond_9
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->releaseVelocity()V

    .line 198
    iput-boolean v4, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    .line 200
    :cond_a
    return p1
.end method

.method protected onAttachedToWindow()V
    .locals 0

    .line 72
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onAttachedToWindow()V

    .line 73
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 74
    return-void
.end method

.method protected onDetachedFromWindow()V
    .locals 0

    .line 218
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->releaseVelocity()V

    .line 219
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->resetPosition()V

    .line 220
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onDetachedFromWindow()V

    .line 221
    return-void
.end method

.method protected onFinishInflate()V
    .locals 0

    .line 91
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onFinishInflate()V

    .line 92
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 93
    return-void
.end method

.method public onInterceptTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 0

    .line 147
    iget-boolean p1, p0, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->dragging:Z

    return p1
.end method

.method protected onMeasure(II)V
    .locals 12

    .line 97
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 98
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 99
    if-nez v0, :cond_0

    return-void

    .line 101
    :cond_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredWidth()I

    move-result v1

    .line 102
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredHeight()I

    move-result v2

    .line 103
    if-lez v1, :cond_9

    if-gtz v2, :cond_1

    goto/16 :goto_3

    .line 104
    :cond_1
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getResources()Landroid/content/res/Resources;

    move-result-object v3

    invoke-virtual {v3}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v3

    iget v3, v3, Landroid/util/DisplayMetrics;->density:F

    .line 105
    const/high16 v4, 0x42500000    # 52.0f

    mul-float v4, v4, v3

    invoke-static {v4}, Ljava/lang/Math;->round(F)I

    move-result v4

    .line 106
    nop

    .line 107
    const/4 v5, 0x0

    const/4 v6, 0x0

    :goto_0
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v7

    if-ge v5, v7, :cond_6

    .line 108
    invoke-virtual {v0, v5}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v7

    .line 110
    invoke-virtual {v7}, Landroid/view/View;->getVisibility()I

    move-result v8

    const/16 v9, 0x8

    if-ne v8, v9, :cond_2

    goto :goto_2

    .line 111
    :cond_2
    nop

    .line 112
    const v8, 0x7f0f0183

    invoke-virtual {v7, v8}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object v8

    .line 113
    instance-of v9, v8, Landroid/widget/TextView;

    if-eqz v9, :cond_3

    .line 114
    check-cast v8, Landroid/widget/TextView;

    .line 116
    invoke-virtual {v8}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v9

    invoke-virtual {v8}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v10

    invoke-interface {v10}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v9, v10}, Landroid/text/TextPaint;->measureText(Ljava/lang/String;)F

    move-result v9

    float-to-double v9, v9

    invoke-static {v9, v10}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v9

    double-to-int v9, v9

    .line 117
    invoke-virtual {v8}, Landroid/widget/TextView;->getPaddingLeft()I

    move-result v10

    add-int/2addr v9, v10

    .line 118
    invoke-virtual {v8}, Landroid/widget/TextView;->getPaddingRight()I

    move-result v8

    add-int/2addr v9, v8

    const/high16 v8, 0x41000000    # 8.0f

    mul-float v8, v8, v3

    invoke-static {v8}, Ljava/lang/Math;->round(F)I

    move-result v8

    add-int/2addr v9, v8

    .line 117
    invoke-static {v4, v9}, Ljava/lang/Math;->max(II)I

    move-result v8

    goto :goto_1

    .line 113
    :cond_3
    move v8, v4

    .line 120
    :goto_1
    add-int/2addr v6, v8

    .line 121
    invoke-virtual {v7}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v9

    check-cast v9, Landroid/widget/LinearLayout$LayoutParams;

    .line 123
    iget v10, v9, Landroid/widget/LinearLayout$LayoutParams;->width:I

    const/high16 v11, 0x3f800000    # 1.0f

    if-ne v10, v8, :cond_4

    iget v10, v9, Landroid/widget/LinearLayout$LayoutParams;->height:I

    if-ne v10, v2, :cond_4

    iget v10, v9, Landroid/widget/LinearLayout$LayoutParams;->weight:F

    cmpl-float v10, v10, v11

    if-eqz v10, :cond_5

    .line 124
    :cond_4
    iput v8, v9, Landroid/widget/LinearLayout$LayoutParams;->width:I

    .line 125
    iput v2, v9, Landroid/widget/LinearLayout$LayoutParams;->height:I

    .line 126
    iput v11, v9, Landroid/widget/LinearLayout$LayoutParams;->weight:F

    .line 127
    invoke-virtual {v7, v9}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 107
    :cond_5
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 130
    :cond_6
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v3

    .line 131
    invoke-static {v1, v6}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 132
    iget v4, v3, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v4, v1, :cond_7

    iget v4, v3, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v4, v2, :cond_8

    .line 133
    :cond_7
    iput v1, v3, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 134
    iput v2, v3, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 135
    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 137
    :cond_8
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 138
    return-void

    .line 103
    :cond_9
    :goto_3
    return-void
.end method

.method public onTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 0

    .line 153
    const/4 p1, 0x1

    return p1
.end method

.method public putCandidates(Ljava/util/List;)I
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/google/android/apps/inputmethod/libs/framework/core/Candidate;",
            ">;)I"
        }
    .end annotation

    .line 45
    const/4 v0, 0x0

    if-eqz p1, :cond_1

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    .line 52
    :cond_0
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->resetPosition()V

    .line 53
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I

    move-result p1

    .line 54
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 55
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 56
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->requestLayout()V

    .line 57
    return p1

    .line 46
    :cond_1
    :goto_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->clearCandidates()V

    .line 47
    return v0
.end method
