.class public final Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;
.source "HorizontalReadingTextCandidateHolderView.java"


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    .line 18
    invoke-direct {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;)V

    .line 19
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 22
    invoke-direct {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 23
    return-void
.end method

.method private candidateLayout()Landroid/widget/LinearLayout;
    .locals 3

    .line 101
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildCount()I

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return-object v1

    .line 102
    :cond_0
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    .line 103
    instance-of v2, v0, Landroid/widget/LinearLayout;

    if-eqz v2, :cond_1

    move-object v1, v0

    check-cast v1, Landroid/widget/LinearLayout;

    :cond_1
    return-object v1
.end method

.method private setHorizontalCandidateLayout()V
    .locals 2

    .line 94
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 95
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getOrientation()I

    move-result v1

    if-eqz v1, :cond_0

    .line 96
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 98
    :cond_0
    return-void
.end method


# virtual methods
.method public clearCandidates()V
    .locals 1

    .line 42
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->clearCandidates()V

    .line 43
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 44
    return-void
.end method

.method protected onFinishInflate()V
    .locals 0

    .line 48
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onFinishInflate()V

    .line 49
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 50
    return-void
.end method

.method protected onMeasure(II)V
    .locals 8

    .line 54
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 55
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 56
    if-nez v0, :cond_0

    return-void

    .line 58
    :cond_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredWidth()I

    move-result v1

    .line 59
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredHeight()I

    move-result v2

    .line 60
    nop

    .line 61
    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_0
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v6

    const/16 v7, 0x8

    if-ge v4, v6, :cond_2

    .line 62
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v6

    invoke-virtual {v6}, Landroid/view/View;->getVisibility()I

    move-result v6

    if-eq v6, v7, :cond_1

    add-int/lit8 v5, v5, 0x1

    .line 61
    :cond_1
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 64
    :cond_2
    if-lez v1, :cond_a

    if-lez v2, :cond_a

    if-nez v5, :cond_3

    goto :goto_3

    .line 66
    :cond_3
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 67
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v4

    .line 68
    if-eqz v4, :cond_5

    iget v6, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v6, v1, :cond_4

    iget v6, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v6, v2, :cond_5

    .line 70
    :cond_4
    iput v1, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 71
    iput v2, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 72
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 74
    :cond_5
    div-int/2addr v1, v5

    const/4 v4, 0x1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 75
    nop

    :goto_1
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v4

    if-ge v3, v4, :cond_9

    .line 76
    invoke-virtual {v0, v3}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v4

    .line 79
    invoke-virtual {v4}, Landroid/view/View;->getVisibility()I

    move-result v5

    if-ne v5, v7, :cond_6

    goto :goto_2

    .line 80
    :cond_6
    invoke-virtual {v4}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v5

    .line 81
    if-eqz v5, :cond_8

    iget v6, v5, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v6, v1, :cond_7

    iget v6, v5, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v6, v2, :cond_8

    .line 82
    :cond_7
    iput v1, v5, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 83
    iput v2, v5, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 84
    invoke-virtual {v4, v5}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 75
    :cond_8
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 90
    :cond_9
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 91
    return-void

    .line 64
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

    .line 27
    const/4 v0, 0x0

    if-eqz p1, :cond_1

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    .line 34
    :cond_0
    invoke-super {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->putCandidates(Ljava/util/List;)I

    move-result p1

    .line 35
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setVisibility(I)V

    .line 36
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->requestLayout()V

    .line 37
    return p1

    .line 28
    :cond_1
    :goto_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->clearCandidates()V

    .line 29
    return v0
.end method
