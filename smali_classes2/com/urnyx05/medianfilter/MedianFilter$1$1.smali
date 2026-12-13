.class Lcom/urnyx05/medianfilter/MedianFilter$1$1;
.super Ljava/lang/Object;
.source "MedianFilter.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/urnyx05/medianfilter/MedianFilter$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/urnyx05/medianfilter/MedianFilter$1;


# direct methods
.method constructor <init>(Lcom/urnyx05/medianfilter/MedianFilter$1;)V
    .locals 0
    .param p1, "this$0"    # Lcom/urnyx05/medianfilter/MedianFilter$1;

    .line 25
    iput-object p1, p0, Lcom/urnyx05/medianfilter/MedianFilter$1$1;->this$0:Lcom/urnyx05/medianfilter/MedianFilter$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 29
    iget-object v0, p0, Lcom/urnyx05/medianfilter/MedianFilter$1$1;->this$0:Lcom/urnyx05/medianfilter/MedianFilter$1;

    iget-object v0, v0, Lcom/urnyx05/medianfilter/MedianFilter$1;->val$file:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    .line 31
    .local v0, "path":Ljava/lang/String;
    const/4 v1, 0x1

    invoke-static {v0, v1}, Lorg/opencv/imgcodecs/Imgcodecs;->imread(Ljava/lang/String;I)Lorg/opencv/core/Mat;

    move-result-object v1

    .line 32
    .local v1, "src":Lorg/opencv/core/Mat;
    invoke-virtual {v1}, Lorg/opencv/core/Mat;->clone()Lorg/opencv/core/Mat;

    move-result-object v2

    .line 33
    .local v2, "dst":Lorg/opencv/core/Mat;
    invoke-virtual {v1}, Lorg/opencv/core/Mat;->empty()Z

    move-result v3

    const/4 v4, 0x0

    if-nez v3, :cond_0

    invoke-virtual {v2}, Lorg/opencv/core/Mat;->empty()Z

    move-result v3

    if-nez v3, :cond_0

    .line 34
    const/4 v3, 0x3

    invoke-static {v1, v2, v3}, Lorg/opencv/imgproc/Imgproc;->medianBlur(Lorg/opencv/core/Mat;Lorg/opencv/core/Mat;I)V

    .line 35
    invoke-static {v0, v2}, Lorg/opencv/imgcodecs/Imgcodecs;->imwrite(Ljava/lang/String;Lorg/opencv/core/Mat;)Z

    .line 36
    sget-object v3, Lcom/FixBSG;->appContext:Landroid/content/Context;

    const-string v5, "Post processing finished"

    invoke-static {v3, v5, v4}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v3

    invoke-virtual {v3}, Landroid/widget/Toast;->show()V

    goto :goto_0

    .line 37
    :cond_0
    sget-object v3, Lcom/FixBSG;->appContext:Landroid/content/Context;

    const-string v5, "src or dst were empty"

    invoke-static {v3, v5, v4}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v3

    invoke-virtual {v3}, Landroid/widget/Toast;->show()V

    .line 39
    :goto_0
    return-void
.end method
