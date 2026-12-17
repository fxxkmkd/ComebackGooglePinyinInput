.class public final Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;
.super Landroid/widget/LinearLayout;
.source "DigitSymbolPanel.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# static fields
.field private static final HEADER_GROUP:I = 0x7f0f0050

.field private static final PAIR_OPENERS:Ljava/lang/String; = "([{<\"\uff08\uff3b\uff5b\u3008\u300a\u3010\u3014\u2018\u201c\u300c\u300e\u00ab\u2039\u275b\u275d\u2768\u2772\u2774\u3018\ufe35\ufe37\ufe39\ufe3b\ufe3d\ufe3f\ufe41"

.field private static final ROWS:[Ljava/lang/String;

.field private static final SYMBOL_PALETTE:I = 0x7f0401ce

.field private static final T9_ROWS:[Ljava/lang/String;


# instance fields
.field private arrow:Landroid/widget/TextView;

.field private final connection:Landroid/view/inputmethod/InputConnection;

.field private expanded:Z

.field private final foreground:Landroid/content/res/ColorStateList;

.field private final ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

.field private page:Landroid/widget/ScrollView;

.field private pageHeight:I

.field private final pending:Ljava/lang/String;

.field private rowHeight:I

.field private topInset:I


# direct methods
.method static constructor <clinit>()V
    .locals 7

    .line 20
    const/4 v0, 0x4

    new-array v1, v0, [Ljava/lang/String;

    const/4 v2, 0x0

    const-string v3, ", : - / % \u00a5"

    aput-object v3, v1, v2

    const/4 v3, 0x1

    const-string v4, "$ @ # ^ + \u2212"

    aput-object v4, v1, v3

    const/4 v4, 0x2

    const-string v5, "\u00d7 \u00f7 = () \u00b0 \u2103"

    aput-object v5, v1, v4

    const/4 v5, 0x3

    const-string v6, "\u00b0F \u00a3 \u20ac"

    aput-object v6, v1, v5

    sput-object v1, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    .line 23
    const/16 v1, 0xd

    new-array v1, v1, [Ljava/lang/String;

    const-string v6, "\uff0c \u3002 \uff1f \uff01 \u2026\u2026 \uff5e #"

    aput-object v6, v1, v2

    const-string v2, "\uff1a \u3001 \u201c\u201d \u2018\u2019 \uff08\uff09 -"

    aput-object v2, v1, v3

    const-string v2, "\u2014\u2014 \uff1b @ * _ ~"

    aput-object v2, v1, v4

    const-string v2, "% & \u00b7 \u2022 / \\"

    aput-object v2, v1, v5

    const-string v2, "\u300a\u300b \u3008\u3009 \u300c\u300d \u300e\u300f \u3014\u3015 \u3010\u3011"

    aput-object v2, v1, v0

    const-string v0, "\uff3b\uff3d [] \uff5b\uff5d {} () <>"

    const/4 v2, 0x5

    aput-object v0, v1, v2

    const-string v0, "+ \u2212 \u00d7 \u00f7 = ^"

    const/4 v2, 0x6

    aput-object v0, v1, v2

    const-string v0, "\u00a5 $ \u00a3 \u20ac \u00b0C \u00b0F"

    const/4 v2, 0x7

    aput-object v0, v1, v2

    const-string v0, ", . : ; ? !"

    const/16 v2, 0x8

    aput-object v0, v1, v2

    const-string v0, "\uff5c | \u2190 \u2191 \u2192 \u2193"

    const/16 v2, 0x9

    aput-object v0, v1, v2

    const-string v0, "\" \' \u2026 \uffe5 \uff04 \uffe1"

    const/16 v2, 0xa

    aput-object v0, v1, v2

    const-string v0, "\uff0b \uff0d \uff0f \uff3c \uff1d \u00b0"

    const/16 v2, 0xb

    aput-object v0, v1, v2

    const-string v0, "\uff0a \uff03 \uff20 \uff05 \uff06 \uff3f"

    const/16 v2, 0xc

    aput-object v0, v1, v2

    sput-object v1, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->T9_ROWS:[Ljava/lang/String;

    return-void
.end method

.method private constructor <init>(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Landroid/view/View;Ljava/lang/String;)V
    .locals 11

    .line 43
    invoke-virtual {p2}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-direct {p0, v0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 44
    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    .line 45
    invoke-virtual {p1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object v0

    iput-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    .line 46
    iput-object p3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->pending:Ljava/lang/String;

    .line 47
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setOrientation(I)V

    .line 48
    const/4 v1, 0x0

    invoke-virtual {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setLayoutDirection(I)V

    .line 49
    invoke-virtual {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setClickable(Z)V

    .line 52
    invoke-static {p1}, Landroid/view/LayoutInflater;->from(Landroid/content/Context;)Landroid/view/LayoutInflater;

    move-result-object p1

    const v2, 0x7f0401ce

    const/4 v3, 0x0

    invoke-virtual {p1, v2, v3, v1}, Landroid/view/LayoutInflater;->inflate(ILandroid/view/ViewGroup;Z)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/view/ViewGroup;

    .line 54
    invoke-virtual {p1, v1}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v2

    check-cast v2, Landroid/widget/TextView;

    invoke-virtual {v2}, Landroid/widget/TextView;->getTextColors()Landroid/content/res/ColorStateList;

    move-result-object v2

    iput-object v2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->foreground:Landroid/content/res/ColorStateList;

    .line 55
    invoke-virtual {p1}, Landroid/view/ViewGroup;->getBackground()Landroid/graphics/drawable/Drawable;

    move-result-object p1

    invoke-virtual {p0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 56
    const p1, 0x7f0f0050

    invoke-virtual {p2, p1}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object p1

    .line 57
    const/high16 v2, 0x42200000    # 40.0f

    if-eqz p1, :cond_0

    invoke-virtual {p1}, Landroid/view/View;->getHeight()I

    move-result v3

    if-lez v3, :cond_0

    invoke-virtual {p1}, Landroid/view/View;->getHeight()I

    move-result p1

    goto :goto_0

    .line 58
    :cond_0
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getResources()Landroid/content/res/Resources;

    move-result-object p1

    invoke-virtual {p1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p1

    iget p1, p1, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, v2

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    .line 59
    :goto_0
    const-string v3, "\uff0c"

    invoke-virtual {v3, p3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    const-string v4, ""

    const-string v5, " "

    const/high16 v6, 0x40e00000    # 7.0f

    const/4 v7, -0x1

    if-eqz v3, :cond_3

    .line 62
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getResources()Landroid/content/res/Resources;

    move-result-object p3

    invoke-virtual {p3}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p3

    iget p3, p3, Landroid/util/DisplayMetrics;->density:F

    mul-float p3, p3, v2

    invoke-static {p3}, Ljava/lang/Math;->round(F)I

    move-result p3

    .line 63
    invoke-static {p1, p3}, Ljava/lang/Math;->min(II)I

    move-result p3

    iput p3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    .line 64
    iget p3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    sub-int/2addr p1, p3

    invoke-static {v1, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->topInset:I

    .line 65
    iget p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    invoke-virtual {p2}, Landroid/view/View;->getHeight()I

    move-result p3

    iget v2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->topInset:I

    sub-int/2addr p3, v2

    .line 66
    invoke-virtual {p2}, Landroid/view/View;->getPaddingTop()I

    move-result v2

    sub-int/2addr p3, v2

    invoke-virtual {p2}, Landroid/view/View;->getPaddingBottom()I

    move-result p2

    sub-int/2addr p3, p2

    .line 65
    invoke-static {p1, p3}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->pageHeight:I

    .line 67
    invoke-virtual {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setOrientation(I)V

    .line 68
    invoke-virtual {p0, v6}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->setWeightSum(F)V

    .line 69
    new-instance p1, Landroid/widget/ScrollView;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object p2

    invoke-direct {p1, p2}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    .line 70
    new-instance p1, Landroid/widget/LinearLayout;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object p2

    invoke-direct {p1, p2}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 71
    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 72
    iget-object p2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    new-instance p3, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v0, -0x2

    invoke-direct {p3, v7, v0}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p2, p1, p3}, Landroid/widget/ScrollView;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 74
    sget-object p2, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->T9_ROWS:[Ljava/lang/String;

    array-length p3, p2

    const/4 v0, 0x0

    :goto_1
    if-ge v0, p3, :cond_2

    aget-object v2, p2, v0

    .line 75
    new-instance v3, Landroid/widget/LinearLayout;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object v6

    invoke-direct {v3, v6}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 76
    invoke-virtual {v2, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v2

    array-length v6, v2

    const/4 v8, 0x0

    :goto_2
    if-ge v8, v6, :cond_1

    aget-object v9, v2, v8

    invoke-direct {p0, v3, v9}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    .line 77
    :cond_1
    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    iget v6, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    invoke-direct {v2, v7, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, v3, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 74
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 79
    :cond_2
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    iget p3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    const/high16 v0, 0x40c00000    # 6.0f

    invoke-direct {p2, v1, p3, v0}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {p0, p1, p2}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 80
    invoke-direct {p0, p0, v4}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object p1

    iput-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    .line 81
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    invoke-virtual {p1}, Landroid/widget/TextView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object p1

    iget p2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    iput p2, p1, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 82
    invoke-direct {p0, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expand(Z)V

    .line 83
    return-void

    .line 85
    :cond_3
    invoke-virtual {p2}, Landroid/view/View;->getHeight()I

    move-result p2

    sget-object v2, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    array-length v2, v2

    div-int/2addr p2, v2

    invoke-static {p1, p2}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    .line 86
    const/4 p2, 0x0

    :goto_3
    sget-object v2, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    array-length v2, v2

    if-ge p2, v2, :cond_6

    .line 87
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object v3

    invoke-direct {v2, v3}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 88
    invoke-virtual {v2, v6}, Landroid/widget/LinearLayout;->setWeightSum(F)V

    .line 89
    sget-object v3, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ROWS:[Ljava/lang/String;

    aget-object v3, v3, p2

    invoke-virtual {v3, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v8, v3

    const/4 v9, 0x0

    :goto_4
    if-ge v9, v8, :cond_4

    aget-object v10, v3, v9

    invoke-direct {p0, v2, v10}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    add-int/lit8 v9, v9, 0x1

    goto :goto_4

    .line 90
    :cond_4
    if-nez p2, :cond_5

    invoke-direct {p0, v2, v4}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v3

    iput-object v3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    .line 91
    :cond_5
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v3, v7, p1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p0, v2, v3}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 86
    add-int/lit8 p2, p2, 0x1

    goto :goto_3

    .line 93
    :cond_6
    if-nez p3, :cond_7

    goto :goto_5

    :cond_7
    const/4 v0, 0x0

    :goto_5
    invoke-direct {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expand(Z)V

    .line 94
    return-void
.end method

.method public static afterCommit(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Ljava/lang/CharSequence;)V
    .locals 1

    .line 146
    iget-boolean v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->t9CommaPending:Z

    if-eqz v0, :cond_0

    const-string v0, "\uff0c"

    invoke-static {v0, p1}, Landroid/text/TextUtils;->equals(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 147
    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->t9CommaPending:Z

    .line 148
    invoke-static {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->attach(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Ljava/lang/String;)V

    .line 150
    :cond_0
    return-void
.end method

.method private static attach(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Ljava/lang/String;)V
    .locals 4

    .line 196
    invoke-virtual {p0}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getKeyboardArea()Landroid/view/View;

    move-result-object v0

    .line 197
    instance-of v1, v0, Landroid/widget/FrameLayout;

    if-nez v1, :cond_0

    return-void

    .line 198
    :cond_0
    new-instance v1, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    invoke-direct {v1, p0, v0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;-><init>(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Landroid/view/View;Ljava/lang/String;)V

    .line 199
    iput-object v1, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 200
    new-instance p0, Landroid/widget/FrameLayout$LayoutParams;

    const/4 p1, -0x2

    const/16 v2, 0x30

    const/4 v3, -0x1

    invoke-direct {p0, v3, p1, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 202
    iget p1, v1, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->topInset:I

    iput p1, p0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    .line 203
    check-cast v0, Landroid/widget/FrameLayout;

    invoke-virtual {v0, v1, p0}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 204
    return-void
.end method

.method private cell(Landroid/widget/LinearLayout;Ljava/lang/String;)Landroid/widget/TextView;
    .locals 4

    .line 97
    new-instance v0, Landroid/widget/TextView;

    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 98
    const/16 v1, 0x11

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 99
    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->foreground:Landroid/content/res/ColorStateList;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextColor(Landroid/content/res/ColorStateList;)V

    .line 100
    const/high16 v1, 0x41980000    # 19.0f

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 101
    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 102
    invoke-virtual {v0}, Landroid/widget/TextView;->setSingleLine()V

    .line 103
    invoke-virtual {v0, p0}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 104
    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/high16 v2, 0x3f800000    # 1.0f

    const/4 v3, 0x0

    invoke-direct {p2, v3, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {p1, v0, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 105
    return-object v0
.end method

.method public static dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V
    .locals 2

    .line 129
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->t9CommaPending:Z

    .line 130
    iget-object v0, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 131
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    .line 132
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getParent()Landroid/view/ViewParent;

    move-result-object p0

    instance-of p0, p0, Landroid/view/ViewGroup;

    if-eqz p0, :cond_0

    .line 133
    invoke-virtual {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getParent()Landroid/view/ViewParent;

    move-result-object p0

    check-cast p0, Landroid/view/ViewGroup;

    invoke-virtual {p0, v0}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    .line 135
    :cond_0
    return-void
.end method

.method private expand(Z)V
    .locals 6

    .line 109
    iput-boolean p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expanded:Z

    .line 110
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    if-eqz p1, :cond_0

    const-string v1, "\ufe3f"

    goto :goto_0

    :cond_0
    const-string v1, "\ufe40"

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 111
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    if-eqz p1, :cond_1

    const-string v1, "\u6536\u8d77\u7b26\u53f7"

    goto :goto_1

    :cond_1
    const-string v1, "\u5c55\u5f00\u7b26\u53f7"

    :goto_1
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 112
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    const/16 v1, 0x8

    const/4 v2, 0x1

    const/4 v3, 0x0

    if-eqz v0, :cond_6

    .line 113
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    invoke-virtual {v0, v3}, Landroid/widget/ScrollView;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/view/ViewGroup;

    .line 114
    if-nez p1, :cond_2

    iget-object v4, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    invoke-virtual {v4, v3, v3}, Landroid/widget/ScrollView;->scrollTo(II)V

    .line 115
    :cond_2
    nop

    :goto_2
    invoke-virtual {v0}, Landroid/view/ViewGroup;->getChildCount()I

    move-result v4

    if-ge v2, v4, :cond_4

    .line 116
    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v4

    if-eqz p1, :cond_3

    const/4 v5, 0x0

    goto :goto_3

    :cond_3
    const/16 v5, 0x8

    :goto_3
    invoke-virtual {v4, v5}, Landroid/view/View;->setVisibility(I)V

    .line 115
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 118
    :cond_4
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    invoke-virtual {v0}, Landroid/widget/ScrollView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    .line 119
    if-eqz p1, :cond_5

    iget p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->pageHeight:I

    goto :goto_4

    :cond_5
    iget p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->rowHeight:I

    :goto_4
    iput p1, v0, Landroid/view/ViewGroup$LayoutParams;->height:I

    .line 120
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->page:Landroid/widget/ScrollView;

    invoke-virtual {p1, v0}, Landroid/widget/ScrollView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 121
    return-void

    .line 123
    :cond_6
    nop

    :goto_5
    invoke-virtual {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getChildCount()I

    move-result v0

    if-ge v2, v0, :cond_8

    .line 124
    invoke-virtual {p0, v2}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getChildAt(I)Landroid/view/View;

    move-result-object v0

    if-eqz p1, :cond_7

    const/4 v4, 0x0

    goto :goto_6

    :cond_7
    const/16 v4, 0x8

    :goto_6
    invoke-virtual {v0, v4}, Landroid/view/View;->setVisibility(I)V

    .line 123
    add-int/lit8 v2, v2, 0x1

    goto :goto_5

    .line 126
    :cond_8
    return-void
.end method

.method private getPairCaretTarget(Z)I
    .locals 3

    .line 161
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getExtractedTextInApp(I)Landroid/view/inputmethod/ExtractedText;

    move-result-object v0

    .line 162
    if-eqz v0, :cond_1

    iget v1, v0, Landroid/view/inputmethod/ExtractedText;->startOffset:I

    if-ltz v1, :cond_1

    iget v1, v0, Landroid/view/inputmethod/ExtractedText;->selectionStart:I

    if-ltz v1, :cond_1

    iget v1, v0, Landroid/view/inputmethod/ExtractedText;->selectionEnd:I

    if-gez v1, :cond_0

    goto :goto_0

    .line 164
    :cond_0
    iget v1, v0, Landroid/view/inputmethod/ExtractedText;->selectionStart:I

    iget v2, v0, Landroid/view/inputmethod/ExtractedText;->selectionEnd:I

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    .line 165
    iget v0, v0, Landroid/view/inputmethod/ExtractedText;->startOffset:I

    add-int/2addr v0, v1

    xor-int/lit8 p1, p1, 0x1

    add-int/2addr v0, p1

    return v0

    .line 163
    :cond_1
    :goto_0
    const/4 p1, -0x1

    return p1
.end method

.method private insertPair(Ljava/lang/CharSequence;Z)V
    .locals 3

    .line 177
    invoke-direct {p0, p2}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->getPairCaretTarget(Z)I

    move-result v0

    .line 178
    nop

    .line 179
    iget-object v1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    invoke-interface {v1}, Landroid/view/inputmethod/InputConnection;->beginBatchEdit()Z

    .line 181
    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz p2, :cond_0

    .line 182
    :try_start_0
    iget-object p2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {p2, v1, v2, p1, v2}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->replaceText(IILjava/lang/CharSequence;Z)Z

    move-result v1

    goto :goto_0

    .line 184
    :cond_0
    iget-object p2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {p2, p1, v2, v1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 185
    nop

    .line 188
    :goto_0
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    invoke-interface {p1}, Landroid/view/inputmethod/InputConnection;->endBatchEdit()Z

    .line 189
    nop

    .line 192
    if-eqz v1, :cond_1

    invoke-direct {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->moveCaretInsidePair(I)V

    .line 193
    :cond_1
    return-void

    .line 188
    :catchall_0
    move-exception p1

    iget-object p2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    invoke-interface {p2}, Landroid/view/inputmethod/InputConnection;->endBatchEdit()Z

    .line 189
    throw p1
.end method

.method private static isPairedSymbol(Ljava/lang/CharSequence;)Z
    .locals 3

    .line 153
    const/4 v0, 0x0

    if-eqz p0, :cond_0

    invoke-interface {p0}, Ljava/lang/CharSequence;->length()I

    move-result v1

    const/4 v2, 0x2

    if-ne v1, v2, :cond_0

    .line 154
    invoke-interface {p0, v0}, Ljava/lang/CharSequence;->charAt(I)C

    move-result p0

    const-string v1, "([{<\"\uff08\uff3b\uff5b\u3008\u300a\u3010\u3014\u2018\u201c\u300c\u300e\u00ab\u2039\u275b\u275d\u2768\u2772\u2774\u3018\ufe35\ufe37\ufe39\ufe3b\ufe3d\ufe3f\ufe41"

    invoke-virtual {v1, p0}, Ljava/lang/String;->indexOf(I)I

    move-result p0

    if-ltz p0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    nop

    .line 153
    :goto_0
    return v0
.end method

.method private moveCaretInsidePair(I)V
    .locals 1

    .line 169
    if-ltz p1, :cond_0

    .line 170
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v0, p1, p1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->setSelectionInApp(II)V

    goto :goto_0

    .line 172
    :cond_0
    iget-object p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    const/4 v0, -0x1

    invoke-virtual {p1, v0, v0}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->offsetSelection(II)V

    .line 174
    :goto_0
    return-void
.end method

.method public static show(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Z)V
    .locals 3

    .line 138
    invoke-static {p0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V

    .line 139
    invoke-virtual {p0}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    .line 140
    :cond_0
    const-string v0, "."

    if-eqz p1, :cond_1

    const/4 v1, 0x0

    const/4 v2, 0x1

    invoke-virtual {p0, v0, v1, v2}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V

    .line 141
    :cond_1
    if-eqz p1, :cond_2

    goto :goto_0

    :cond_2
    const/4 v0, 0x0

    :goto_0
    invoke-static {p0, v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->attach(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;Ljava/lang/String;)V

    .line 142
    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 4

    .line 207
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    iget-object v0, v0, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->digitSymbolPanel:Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;

    if-eq v0, p0, :cond_0

    return-void

    .line 208
    :cond_0
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->arrow:Landroid/widget/TextView;

    const/4 v1, 0x1

    if-ne p1, v0, :cond_1

    .line 209
    iget-boolean p1, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expanded:Z

    xor-int/2addr p1, v1

    invoke-direct {p0, p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->expand(Z)V

    .line 210
    return-void

    .line 212
    :cond_1
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-static {v0}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->dismiss(Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;)V

    .line 213
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    if-eqz v0, :cond_8

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    iget-object v2, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v2}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->getCurrentInputConnection()Landroid/view/inputmethod/InputConnection;

    move-result-object v2

    if-eq v0, v2, :cond_2

    goto :goto_2

    .line 214
    :cond_2
    check-cast p1, Landroid/widget/TextView;

    invoke-virtual {p1}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object p1

    .line 215
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->pending:Ljava/lang/String;

    const/4 v2, 0x0

    if-nez v0, :cond_4

    .line 216
    invoke-static {p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->isPairedSymbol(Ljava/lang/CharSequence;)Z

    move-result v0

    .line 217
    if-eqz v0, :cond_3

    invoke-direct {p0, p1, v2}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->insertPair(Ljava/lang/CharSequence;Z)V

    goto :goto_0

    .line 218
    :cond_3
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v0, p1, v2, v1}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->commitText(Ljava/lang/CharSequence;ZI)V

    goto :goto_0

    .line 219
    :cond_4
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->pending:Ljava/lang/String;

    iget-object v3, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    invoke-interface {v3, v1, v2}, Landroid/view/inputmethod/InputConnection;->getTextBeforeCursor(II)Ljava/lang/CharSequence;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/text/TextUtils;->equals(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_6

    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->connection:Landroid/view/inputmethod/InputConnection;

    .line 220
    invoke-interface {v0, v2}, Landroid/view/inputmethod/InputConnection;->getSelectedText(I)Ljava/lang/CharSequence;

    move-result-object v0

    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_7

    .line 221
    invoke-static {p1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->isPairedSymbol(Ljava/lang/CharSequence;)Z

    move-result v0

    .line 222
    if-eqz v0, :cond_5

    invoke-direct {p0, p1, v1}, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->insertPair(Ljava/lang/CharSequence;Z)V

    goto :goto_1

    .line 223
    :cond_5
    iget-object v0, p0, Lcom/google/android/inputmethod/pinyin/DigitSymbolPanel;->ime:Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;

    invoke-virtual {v0, v1, v2, p1, v2}, Lcom/google/android/apps/inputmethod/libs/framework/core/GoogleInputMethodService;->replaceText(IILjava/lang/CharSequence;Z)Z

    goto :goto_1

    .line 219
    :cond_6
    :goto_0
    nop

    .line 225
    :cond_7
    :goto_1
    return-void

    .line 213
    :cond_8
    :goto_2
    return-void
.end method
