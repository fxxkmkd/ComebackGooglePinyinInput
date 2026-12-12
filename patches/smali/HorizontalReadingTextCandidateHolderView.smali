.class public final Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;
.super Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;
.source "HorizontalReadingTextCandidateHolderView.java"


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    .line 15
    invoke-direct {p0, p1}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;)V

    .line 16
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 0

    .line 19
    invoke-direct {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 20
    return-void
.end method

.method private candidateLayout()Landroid/widget/LinearLayout;
    .locals 3

    .line 71
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildCount()I

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return-object v1

    .line 72
    :cond_0
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    .line 73
    instance-of v2, v0, Landroid/widget/LinearLayout;

    if-eqz v2, :cond_1

    move-object v1, v0

    check-cast v1, Landroid/widget/LinearLayout;

    :cond_1
    return-object v1
.end method

.method private setHorizontalCandidateLayout()V
    .locals 2

    .line 64
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 65
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getOrientation()I

    move-result v1

    if-eqz v1, :cond_0

    .line 66
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 68
    :cond_0
    return-void
.end method


# virtual methods
.method protected onFinishInflate()V
    .locals 0

    .line 24
    invoke-super {p0}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onFinishInflate()V

    .line 25
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 26
    return-void
.end method

.method protected onMeasure(II)V
    .locals 8

    .line 30
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 31
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->candidateLayout()Landroid/widget/LinearLayout;

    move-result-object v0

    .line 32
    if-nez v0, :cond_0

    return-void

    .line 34
    :cond_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredWidth()I

    move-result v1

    .line 35
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->getMeasuredHeight()I

    move-result v2

    .line 36
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getChildCount()I

    move-result v3

    .line 37
    if-lez v1, :cond_7

    if-lez v2, :cond_7

    if-nez v3, :cond_1

    goto :goto_1

    .line 39
    :cond_1
    invoke-direct {p0}, Lcom/google/android/inputmethod/pinyin/HorizontalReadingTextCandidateHolderView;->setHorizontalCandidateLayout()V

    .line 40
    invoke-virtual {v0}, Landroid/widget/LinearLayout;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v4

    .line 41
    if-eqz v4, :cond_3

    iget v5, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v5, v1, :cond_2

    iget v5, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v5, v2, :cond_3

    .line 43
    :cond_2
    iput v1, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 44
    iput v2, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 45
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 47
    :cond_3
    div-int/2addr v1, v3

    const/4 v4, 0x1

    invoke-static {v4, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 48
    const/4 v4, 0x0

    :goto_0
    if-ge v4, v3, :cond_6

    .line 49
    invoke-virtual {v0, v4}, Landroid/widget/LinearLayout;->getChildAt(I)Landroid/view/View;

    move-result-object v5

    .line 50
    invoke-virtual {v5}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v6

    .line 51
    if-eqz v6, :cond_5

    iget v7, v6, Landroid/view/ViewGroup$LayoutParams;->width:I

    if-ne v7, v1, :cond_4

    iget v7, v6, Landroid/view/ViewGroup$LayoutParams;->height:I

    if-eq v7, v2, :cond_5

    .line 52
    :cond_4
    iput v1, v6, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 53
    iput v2, v6, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 54
    invoke-virtual {v5, v6}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 48
    :cond_5
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 60
    :cond_6
    invoke-super {p0, p1, p2}, Lcom/google/android/apps/inputmethod/libs/framework/keyboard/widget/ReadingTextCandidateHolderView;->onMeasure(II)V

    .line 61
    return-void

    .line 37
    :cond_7
    :goto_1
    return-void
.end method
