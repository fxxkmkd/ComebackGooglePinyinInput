.class public final Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;
.super Landroid/widget/LinearLayout;
.source "DigitSymbolPanel.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# static fields
.field private static final HEADER_GROUP:I = 0x7f0f0050

.field private static final ROWS:[Ljava/lang/String;


# instance fields
.field private arrow:Landroid/widget/TextView;

.field private final connection:Landroid/view/inputmethod/InputConnection;

.field private final foreground:I

.field private final ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

.field private final replacePeriod:Z


# direct methods
.method static constructor <clinit>()V
    .locals 3

    .line 17
    const/4 v0, 0x4

    new-array v0, v0, [Ljava/lang/String;

    const-string v1, ", : - / % \u00a5"

    const/4 v2, 0x0

    aput-object v1, v0, v2

    const-string v1, "$ @ # ^ + \u2212"

    const/4 v2, 0x1

    aput-object v1, v0, v2

    const-string v1, "\u00d7 \u00f7 = () \u00b0 \u2103"

    const/4 v2, 0x2

    aput-object v1, v0, v2

    const-string v1, "\u00b0F \u00a3 \u20ac"

    const/4 v2, 0x3

    aput-object v1, v0, v2

    sput-object v0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    return-void
.end method

.method private constructor <init>(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Landroid/view/View;Z)V
    .locals 7

    .line 28
    invoke-virtual {p2}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-direct {p0, v0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 29
    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    .line 30
    invoke-virtual {p1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object p1

    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    .line 31
    iput-boolean p3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->replacePeriod:Z

    .line 32
    const/4 p1, 0x1

    invoke-virtual {p0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setOrientation(I)V

    .line 33
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setLayoutDirection(I)V

    .line 34
    invoke-virtual {p0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setClickable(Z)V

    .line 35
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object v1

    iget v1, v1, Landroid/content/res/Configuration;->uiMode:I

    and-int/lit8 v1, v1, 0x30

    const/16 v2, 0x20

    if-ne v1, v2, :cond_0

    const/4 v1, 0x1

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    .line 37
    :goto_0
    if-eqz v1, :cond_1

    const v2, -0xd0d09

    goto :goto_1

    :cond_1
    const v2, -0xe9e9e7

    :goto_1
    iput v2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->foreground:I

    .line 38
    if-eqz v1, :cond_2

    const v1, -0xdfdfdd

    goto :goto_2

    :cond_2
    const v1, -0xc0c0a

    :goto_2
    invoke-virtual {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setBackgroundColor(I)V

    .line 39
    const v1, 0x7f0f0050

    invoke-virtual {p2, v1}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object v1

    .line 40
    if-eqz v1, :cond_3

    invoke-virtual {v1}, Landroid/view/View;->getHeight()I

    move-result v2

    if-lez v2, :cond_3

    invoke-virtual {v1}, Landroid/view/View;->getHeight()I

    move-result v1

    goto :goto_3

    .line 41
    :cond_3
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v1

    iget v1, v1, Landroid/util/DisplayMetrics;->density:F

    const/high16 v2, 0x42200000    # 40.0f

    mul-float v1, v1, v2

    invoke-static {v1}, Ljava/lang/Math;->round(F)I

    move-result v1

    .line 42
    :goto_3
    invoke-virtual {p2}, Landroid/view/View;->getHeight()I

    move-result p2

    sget-object v2, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    array-length v2, v2

    div-int/2addr p2, v2

    invoke-static {v1, p2}, Ljava/lang/Math;->min(II)I

    move-result p2

    invoke-static {p1, p2}, Ljava/lang/Math;->max(II)I

    move-result p2

    .line 43
    const/4 v1, 0x0

    :goto_4
    sget-object v2, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    array-length v2, v2

    if-ge v1, v2, :cond_6

    .line 44
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object v3

    invoke-direct {v2, v3}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 45
    const/high16 v3, 0x40e00000    # 7.0f

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setWeightSum(F)V

    .line 46
    sget-object v3, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    aget-object v3, v3, v1

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v4, v3

    const/4 v5, 0x0

    :goto_5
    if-ge v5, v4, :cond_4

    aget-object v6, v3, v5

    invoke-direct {p0, v2, v6}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    add-int/lit8 v5, v5, 0x1

    goto :goto_5

    .line 47
    :cond_4
    if-nez v1, :cond_5

    const-string v3, ""

    invoke-direct {p0, v2, v3}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    .line 48
    :cond_5
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, -0x1

    invoke-direct {v3, v4, p2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p0, v2, v3}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 43
    add-int/lit8 v1, v1, 0x1

    goto :goto_4

    .line 50
    :cond_6
    xor-int/2addr p1, p3

    invoke-direct {p0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expand(Z)V

    .line 51
    return-void
.end method

.method private cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;
    .locals 4

    .line 54
    new-instance v0, Landroid/widget/TextView;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 55
    const/16 v1, 0x11

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 56
    iget v1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->foreground:I

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 57
    const/high16 v1, 0x41980000    # 19.0f

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 58
    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 59
    invoke-virtual {v0}, Landroid/widget/TextView;->setSingleLine()V

    .line 60
    invoke-virtual {v0, p0}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 61
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/high16 v2, 0x3f800000    # 1.0f

    const/4 v3, 0x0

    invoke-direct {p2, v3, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 62
    return-object v0
.end method

.method public static dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V
    .locals 2

    .line 74
    iget-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 75
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 76
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getParent()Landroid/view/ViewParent;

    move-result-object p0

    instance-of p0, p0, Landroid/view/ViewGroup;

    if-eqz p0, :cond_0

    .line 77
    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getParent()Landroid/view/ViewParent;

    move-result-object p0

    check-cast p0, Landroid/view/ViewGroup;

    invoke-virtual {p0, v0}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    .line 79
    :cond_0
    return-void
.end method

.method private expand(Z)V
    .locals 3

    .line 66
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    if-eqz p1, :cond_0

    const-string v1, "\ufe3f"

    goto :goto_0

    :cond_0
    const-string v1, "\ufe40"

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 67
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    if-eqz p1, :cond_1

    const-string v1, "\u6536\u8d77\u7b26\u53f7"

    goto :goto_1

    :cond_1
    const-string v1, "\u5c55\u5f00\u7b26\u53f7"

    :goto_1
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 68
    const/4 v0, 0x1

    :goto_2
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getChildCount()I

    move-result v1

    if-ge v0, v1, :cond_3

    .line 69
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getChildAt(I)Landroid/view/View;

    move-result-object v1

    if-eqz p1, :cond_2

    const/4 v2, 0x0

    goto :goto_3

    :cond_2
    const/16 v2, 0x8

    :goto_3
    invoke-virtual {v1, v2}, Landroid/view/View;->setVisibility(I)V

    .line 68
    add-int/lit8 v0, v0, 0x1

    goto :goto_2

    .line 71
    :cond_3
    return-void
.end method

.method public static show(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Z)V
    .locals 4

    .line 82
    invoke-static {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V

    .line 83
    invoke-virtual {p0}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    .line 84
    :cond_0
    if-eqz p1, :cond_1

    const/4 v0, 0x0

    const/4 v1, 0x1

    const-string v2, "."

    invoke-virtual {p0, v2, v0, v1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V

    .line 85
    :cond_1
    invoke-virtual {p0}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getKeyboardArea()Landroid/view/View;

    move-result-object v0

    .line 86
    instance-of v1, v0, Landroid/widget/FrameLayout;

    if-nez v1, :cond_2

    return-void

    .line 87
    :cond_2
    new-instance v1, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    invoke-direct {v1, p0, v0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;-><init>(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Landroid/view/View;Z)V

    .line 88
    iput-object v1, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 89
    check-cast v0, Landroid/widget/FrameLayout;

    new-instance p0, Landroid/widget/FrameLayout$LayoutParams;

    const/4 p1, -0x2

    const/16 v2, 0x30

    const/4 v3, -0x1

    invoke-direct {p0, v3, p1, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {v0, v1, p0}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 91
    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 4

    .line 94
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    iget-object v0, v0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    if-eq v0, p0, :cond_0

    return-void

    .line 95
    :cond_0
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-ne p1, v0, :cond_2

    .line 96
    invoke-virtual {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getChildAt(I)Landroid/view/View;

    move-result-object p1

    invoke-virtual {p1}, Landroid/view/View;->getVisibility()I

    move-result p1

    if-eqz p1, :cond_1

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    :goto_0
    invoke-direct {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expand(Z)V

    .line 97
    return-void

    .line 99
    :cond_2
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-static {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V

    .line 100
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v3}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object v3

    if-eq v0, v3, :cond_3

    goto :goto_2

    .line 101
    :cond_3
    check-cast p1, Landroid/widget/TextView;

    invoke-virtual {p1}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object p1

    .line 102
    iget-boolean v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->replacePeriod:Z

    if-nez v0, :cond_4

    .line 103
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v0, p1, v2, v1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V

    goto :goto_1

    .line 104
    :cond_4
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    invoke-interface {v0, v1, v2}, Landroid/view/inputmethod/InputConnection;->getTextBeforeCursor(II)Ljava/lang/CharSequence;

    move-result-object v0

    const-string v3, "."

    invoke-static {v3, v0}, Landroid/text/TextUtils;->equals(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_5

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    .line 105
    invoke-interface {v0, v2}, Landroid/view/inputmethod/InputConnection;->getSelectedText(I)Ljava/lang/CharSequence;

    move-result-object v0

    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_5

    .line 106
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v0, v1, v2, p1, v2}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->replaceText(IILjava/lang/CharSequence;Z)Z

    .line 108
    :cond_5
    :goto_1
    return-void

    .line 100
    :cond_6
    :goto_2
    return-void
.end method
