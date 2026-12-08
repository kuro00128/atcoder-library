// rolling hash (mod 2^61-1, random base)
template<class = void> struct RollingHash_t{
  using u64 = unsigned long long;
  static constexpr u64 MOD = (1ULL << 61) - 1;
  static u64 mul(u64 a, u64 b){
    __uint128_t t = (__uint128_t)a * b;
    u64 r = (u64)(t >> 61) + (u64)(t & MOD);
    if(r >= MOD) r -= MOD;
    if(r >= MOD) r -= MOD;
    return r;
  }
  static u64 add(u64 a, u64 b){ a += b; return a >= MOD ? a - MOD : a; }
  static inline u64 base = 0;
  static inline vector<u64> pw{1};
  static void ensure(int n){
    if(base == 0){
      mt19937_64 r(chrono::steady_clock::now().time_since_epoch().count());
      base = r() % (MOD - 2) + 2;
    }
    while((int)pw.size() <= n) pw.push_back(mul(pw.back(), base));
  }
  vector<u64> h;
  template<class S> RollingHash_t(const S& s){
    int n = s.size();
    ensure(n);
    h.assign(n + 1, 0);
    for(int i = 0; i < n; i++) h[i + 1] = add(mul(h[i], base), (u64)s[i] % MOD + 1);
  }
  int size() const { return (int)h.size() - 1; }
  u64 get(int l, int r) const { return add(h[r], MOD - mul(h[l], pw[r - l])); }
  static u64 connect(u64 h1, u64 h2, int len2){ ensure(len2); return add(mul(h1, pw[len2]), h2); }
};
using RollingHash = RollingHash_t<>;
template<class = void> int lcp(const RollingHash& a, int i, const RollingHash& b, int j){
  int lo = 0, hi = min(a.size() - i, b.size() - j);
  while(lo < hi){
    int m = (lo + hi + 1) / 2;
    if(a.get(i, i + m) == b.get(j, j + m)) lo = m;
    else hi = m - 1;
  }
  return lo;
}
