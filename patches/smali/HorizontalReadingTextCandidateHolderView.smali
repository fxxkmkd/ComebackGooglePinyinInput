.class public final Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;
.source "HorizontalReadingTextCandidateHolderView.java"


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    .line 19
    invoke-direct {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;)V

    .line 20
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 23
    invoke-direct {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 24
    return-void
.end method

.method private candidateLayout()Landroid/widget/LinearLayout;
    .locals 3

    .line 124
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildCount()I

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return-object v1

    .line 125
    :cond_0
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    .line 126
    instance-of v2, v0, Landroid/widget/LinearLayout;

    if-eqz v2, :cond_1

    move-object v1, v0

    check-cast v1, Landroid/widget/LinearLayout;

    :cond_1
    return-object v1
.end method

.method private setHorizontalCandidateLayout()V
    .locals 2

    .line 117
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 118
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getOrientation()I

    move-result v1

    if-eqz v1, :cond_0

    .line 119
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 121
    :cond_0
    return-void
.end method

.method private updateHeaderHeight()V
    .locals 4

    .line 56
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    .line 57
    :goto_0
    instance-of v1, v0, Landroid/view/View;

    if-eqz v1, :cond_2

    .line 58
    instance-of v1, v0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;

    if-eqz v1, :cond_1

    .line 59
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v1

    .line 60
    check-cast v0, Lcom/google/android/inputmethod/pinyin/T9HeaderView;

    .line 61
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getVisibility()I

    move-result v2

    const/4 v3, 0x0

    if-nez v2, :cond_0

    if-eqz v1, :cond_0

    .line 62
    iget v1, v1, Landroid/view/ViewGroup$LayoutParams;->height:I

    invoke-static {v3, v1}, Ljava/lang/Math;->max(II)I

    move-result v3

    goto :goto_1

    :cond_0
    nop

    .line 60
    :goto_1
    invoke-virtual {v0, v3}, Lcom/google/android/inputmethod/pinyin/T9HeaderView;->setReadingRowHeight(I)V

    .line 63
    return-void

    .line 65
    :cond_1
    invoke-interface {v0}, Landroid/view/ViewParent;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    goto :goto_0

    .line 67
    :cond_2
    return-void
.end method


# virtual methods
.method public clearCandidates()V
    .locals 1

    .line 44
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->clearCandidates()V

    .line 45
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 46
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 47
    return-void
.end method

.method protected onAttachedToWindow()V
    .locals 0

    .line 51
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onAttachedToWindow()V

    .line 52
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 53
    return-void
.end method

.method protected onFinishInflate()V
    .locals 0

    .line 71
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onFinishInflate()V

    .line 72
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 73
    return-void
.end method

.method protected onMeasure(II)V
    .locals 8

    .line 77
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 78
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 79
    if-nez v0, :cond_0

    return-void

    .line 81
    :cond_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredWidth()I

    move-result v1

    .line 82
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredHeight()I

    move-result v2

    .line 83
    nop

    .line 84
    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_0
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v6

    const/16 v7, 0x8

    if-ge v4, v6, :cond_2

    .line 85
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v6

    invoke-virtual {v6}, Landroid/view/View;->getVisibility()I

    move-result v6

    if-eq v6, v7, :cond_1

    add-int/lit8 v5, v5, 0x1

    .line 84
    :cond_1
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 87
    :cond_2
    if-lez v1, :cond_a

    if-lez v2, :cond_a

    if-nez v5, :cond_3

    goto :goto_3

    .line 89
    :cond_3
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 90
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v4

    .line 91
    if-eqz v4, :cond_5

    iget v6, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v6, v1, :cond_4

    iget v6, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v6, v2, :cond_5

    .line 93
    :cond_4
    iput v1, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 94
    iput v2, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 95
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 97
    :cond_5
    div-int/2addr v1, v5

    const/4 v4, 0x1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 98
    nop

    :goto_1
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v4

    if-ge v3, v4, :cond_9

    .line 99
    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v4

    .line 102
    invoke-virtual {v4}, Landroid/view/View;->getVisibility()I

    move-result v5

    if-ne v5, v7, :cond_6

    goto :goto_2

    .line 103
    :cond_6
    invoke-virtual {v4}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v5

    .line 104
    if-eqz v5, :cond_8

    iget v6, v5, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v6, v1, :cond_7

    iget v6, v5, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v6, v2, :cond_8

    .line 105
    :cond_7
    iput v1, v5, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 106
    iput v2, v5, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 107
    invoke-virtual {v4, v5}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 98
    :cond_8
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 113
    :cond_9
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 114
    return-void

    .line 87
    :cond_a
    :goto_3
    return-void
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

    .line 28
    const/4 v0, 0x0

    if-eqz p1, :cond_1

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    .line 35
    :cond_0
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I

    move-result p1

    .line 36
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 37
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->updateHeaderHeight()V

    .line 38
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->requestLayout()V

    .line 39
    return p1

    .line 29
    :cond_1
    :goto_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->clearCandidates()V

    .line 30
    return v0
.end method
