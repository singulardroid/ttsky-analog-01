/* Search core of route_pixel.py: A* on a two-layer routing grid (metal2 = layer 0, metal3 = layer 1).
 *
 * node  = layer * NX*NY + j * NX + i          (i along x, j along y; grid lines are not equally spaced)
 * state = node * 3 + direction of arrival      (0 = start or via, 1 = horizontal step, 2 = vertical step)
 *
 * w[node]      1 where a wire of this net may sit
 * vok[k]       1 where a via between the two layers may sit (k = j*NX + i)
 * cost[node]   extra cost for entering the node (congestion history, other nets' pin exits, soft-mode penalty)
 * vcost[k]     extra cost for a via at k
 * Returns the number of nodes of the cheapest path from any source to any target (source first), 0 if none.
 */
#include <stdint.h>
#include <stdlib.h>

typedef struct { double f, c; int s; } HE;

static HE *heap = 0;
static int hn = 0, hcap = 0;

static void hpush(double f, double c, int s)
{
    if (hn == hcap) {
        hcap = hcap ? hcap * 2 : 1 << 16;
        heap = (HE *)realloc(heap, (size_t)hcap * sizeof(HE));
    }
    int i = hn++;
    while (i > 0) {
        int p = (i - 1) >> 1;
        if (heap[p].f <= f) break;
        heap[i] = heap[p];
        i = p;
    }
    heap[i].f = f; heap[i].c = c; heap[i].s = s;
}

static HE hpop(void)
{
    HE top = heap[0];
    HE last = heap[--hn];
    int i = 0;
    for (;;) {
        int l = 2 * i + 1, r = l + 1, m;
        if (l >= hn) break;
        m = (r < hn && heap[r].f < heap[l].f) ? r : l;
        if (heap[m].f >= last.f) break;
        heap[i] = heap[m];
        i = m;
    }
    heap[i] = last;
    return top;
}

int astar(int NX, int NY, const uint8_t *w, const uint8_t *vok, const float *cost, const float *vcost,
          const double *dxs, const double *dys, const double *hx, const double *hy,
          int nsrc, const int *src, const double *srccost, const uint8_t *target,
          double cwrong, double cbend, double cvia, int limit, int *path, int maxpath)
{
    int NN = NX * NY, NS = 2 * NN * 3, k, found = -1, pops = 0, n = 0;
    double *best = (double *)malloc((size_t)NS * sizeof(double));
    int *prev = (int *)malloc((size_t)NS * sizeof(int));
    if (!best || !prev) { free(best); free(prev); return 0; }
    for (k = 0; k < NS; k++) { best[k] = 1e30; prev[k] = -1; }
    hn = 0;
    for (k = 0; k < nsrc; k++) {
        int st = src[k] * 3, kk = src[k] % NN;
        if (srccost[k] < best[st]) {
            best[st] = srccost[k];
            hpush(srccost[k] + hx[kk % NX] + hy[kk / NX], srccost[k], st);
        }
    }
    while (hn) {
        HE e = hpop();
        int st = e.s, nd = st / 3, d = st % 3;
        double c = e.c;
        if (c > best[st] + 1e-9) continue;
        if (target[nd]) { found = st; break; }
        if (++pops > limit) break;
        {
            int lay = nd / NN, kk = nd % NN, i = kk % NX, j = kk / NX, t;
            double hz = lay == 0 ? 1.0 : cwrong, vt = lay == 1 ? 1.0 : cwrong;
            int nb[4], dir[4], cnt = 0;
            double len[4];
            if (i > 0)      { nb[cnt] = nd - 1;  len[cnt] = hz * dxs[i - 1]; dir[cnt++] = 1; }
            if (i + 1 < NX) { nb[cnt] = nd + 1;  len[cnt] = hz * dxs[i];     dir[cnt++] = 1; }
            if (j > 0)      { nb[cnt] = nd - NX; len[cnt] = vt * dys[j - 1]; dir[cnt++] = 2; }
            if (j + 1 < NY) { nb[cnt] = nd + NX; len[cnt] = vt * dys[j];     dir[cnt++] = 2; }
            for (t = 0; t < cnt; t++) {
                int b = nb[t], kb, sb;
                double nc;
                if (!w[b]) continue;
                nc = c + len[t] + cost[b] + ((d && d != dir[t]) ? cbend : 0.0);
                sb = b * 3 + dir[t];
                if (nc < best[sb] - 1e-9) {
                    best[sb] = nc; prev[sb] = st;
                    kb = b % NN;
                    hpush(nc + hx[kb % NX] + hy[kb / NX], nc, sb);
                }
            }
            if (vok[kk]) {
                int b = (1 - lay) * NN + kk, sb = b * 3;
                if (w[b]) {
                    double nc = c + cvia + vcost[kk] + cost[b];
                    if (nc < best[sb] - 1e-9) {
                        best[sb] = nc; prev[sb] = st;
                        hpush(nc + hx[i] + hy[j], nc, sb);
                    }
                }
            }
        }
    }
    if (found >= 0) {
        int st = found, a, b;
        while (st >= 0 && n < maxpath) {
            int nd = st / 3;
            if (n == 0 || path[n - 1] != nd) path[n++] = nd;
            st = prev[st];
        }
        for (a = 0, b = n - 1; a < b; a++, b--) { int t = path[a]; path[a] = path[b]; path[b] = t; }
    }
    free(best); free(prev);
    return n;
}
