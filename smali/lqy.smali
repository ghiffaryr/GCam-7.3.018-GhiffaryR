.class public final Llqy;
.super Ljava/lang/Object;
.source "PG"

# interfaces
.implements Llqr;


# instance fields
.field private final a:Llql;


# direct methods
.method public constructor <init>(Llql;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Llqy;->a:Llql;

    return-void
.end method


# virtual methods
.method public final a(Llpp;Lmkn;ZLoac;Z)Loac;
    .locals 3

    invoke-static {p1}, Llqs;->a(Llpp;)Llqs;

    move-result-object v0

    if-nez v0, :cond_0

    sget-object v0, Llqs;->f:Llqs;

    invoke-static {}, Lg57diag;->v11logQuality()V

    :cond_0
    nop

    iget-object v1, p0, Llqy;->a:Llql;

    invoke-interface {v1, p2, v0}, Llql;->b(Lmkn;Llqs;)Llqq;

    move-result-object p2

    if-nez p2, :cond_2

    const-string v2, "0"

    invoke-static {v2}, Lmkn;->a(Ljava/lang/String;)Lmkn;

    move-result-object v2

    invoke-interface {v1, v2, v0}, Llql;->b(Lmkn;Llqs;)Llqq;

    move-result-object v2

    if-eqz v2, :cond_1

    invoke-static {}, Lg57diag;->v11logProfile()V

    move-object p2, v2

    goto :goto_0

    :cond_1
    sget-object v2, Lnzl;->a:Lnzl;

    return-object v2

    :cond_2
    :goto_0
    nop

    invoke-interface {p2}, Llqq;->g()I

    move-result v0

    invoke-static {v0, p1, p3, p4}, Llqk;->a(ILlpp;ZLoac;)I

    move-result p1

    const/4 p4, 0x2

    if-eqz p3, :cond_3

    invoke-static {p2}, Llqv;->a(Llqq;)Llqu;

    move-result-object p2

    const/4 p3, 0x5

    invoke-virtual {p2, p3}, Llqu;->k(I)V

    const/4 p3, 0x1

    invoke-virtual {p2, p3}, Llqu;->m(I)V

    const/high16 p3, 0x10000

    invoke-virtual {p2, p3}, Llqu;->l(I)V

    invoke-virtual {p2, p1}, Llqu;->j(I)V

    invoke-virtual {p2}, Llqu;->a()Llqv;

    move-result-object p1

    goto :goto_1

    :cond_3
    invoke-static {p2}, Llqv;->a(Llqq;)Llqu;

    move-result-object p2

    invoke-virtual {p2, p4}, Llqu;->k(I)V

    const/16 p3, 0x8

    invoke-virtual {p2, p3}, Llqu;->m(I)V

    const p3, 0x8000

    invoke-virtual {p2, p3}, Llqu;->l(I)V

    invoke-virtual {p2, p1}, Llqu;->j(I)V

    invoke-virtual {p2}, Llqu;->a()Llqv;

    move-result-object p1

    :goto_1
    if-eqz p5, :cond_4

    invoke-static {p1}, Llqv;->a(Llqq;)Llqu;

    move-result-object p1

    const/4 p2, 0x3

    invoke-virtual {p1, p2}, Llqu;->h(I)V

    invoke-virtual {p1, p4}, Llqu;->g(I)V

    const p2, 0x2ee00

    invoke-virtual {p1, p2}, Llqu;->f(I)V

    const p2, 0xbb80

    invoke-virtual {p1, p2}, Llqu;->i(I)V

    invoke-virtual {p1}, Llqu;->a()Llqv;

    move-result-object p1

    :cond_4
    invoke-static {p1}, Loac;->b(Ljava/lang/Object;)Loac;

    move-result-object p1

    return-object p1
.end method
