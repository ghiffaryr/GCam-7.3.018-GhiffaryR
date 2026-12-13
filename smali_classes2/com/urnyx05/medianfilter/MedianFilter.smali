.class public Lcom/urnyx05/medianfilter/MedianFilter;
.super Ljava/lang/Object;
.source "MedianFilter.java"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static medianfilter(Ljava/io/File;)V
    .locals 4
    .param p0, "file"    # Ljava/io/File;

    .line 17
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    .line 18
    .local v0, "handler":Landroid/os/Handler;
    new-instance v1, Lcom/urnyx05/medianfilter/MedianFilter$1;

    invoke-direct {v1, v0, p0}, Lcom/urnyx05/medianfilter/MedianFilter$1;-><init>(Landroid/os/Handler;Ljava/io/File;)V

    const-wide/16 v2, 0x64

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 45
    return-void
.end method
