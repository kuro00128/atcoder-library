// unit tests for the pieces that have no judge problem (answers A + B at the end)
#define PROBLEM "https://judge.yosupo.jp/problem/aplusb"
#include "base.hpp"
#include "../lib/pow.hpp"
#include "../lib/rle.hpp"
#include "../lib/geometry.hpp"
#include "../lib/bsearch.hpp"

int main(){
  mt19937_64 rng(1);
  auto rnd = [&](ll l, ll r){ return uniform_int_distribution<ll>(l, r)(rng); };

  // ipow / powmod against a loop
  rep(it, 2000){
    ll x = rnd(-9, 9), n = rnd(0, 18), m = rnd(1, 1000000000);
    ll p = 1; rep(i, n) p *= x;
    assert(ipow(x, n) == p);
    assert(powmod(x, n, m) == ((p % m) + m) % m);
  }
  assert(ipow(2, 62) == (1LL << 62));
  assert(powmod(2, 1000000006, 1000000007) == 1);

  // rle: expanding the result gives the input back, neighbours differ
  rep(it, 2000){
    ll n = rnd(1, 12);
    string s; vector<ll> v;
    rep(i, n){ ll c = rnd(0, 2); s += char('a' + c); v.push_back(c); }
    auto rs = rle(s); auto rv = rle(v);
    string t; vector<ll> w;
    for(auto [c, k] : rs){ assert(k > 0); t += string(k, c); }
    for(auto [c, k] : rv){ assert(k > 0); rep(i, k) w.push_back(c); }
    assert(t == s && w == v);
    rep(i, (ll)rs.size() - 1) assert(rs[i].first != rs[i + 1].first);
    rep(i, (ll)rv.size() - 1) assert(rv[i].first != rv[i + 1].first);
  }

  // geometry
  assert(dot(Point{1, 2}, Point{3, 4}) == 11);
  assert(cross(Point{1, 0}, Point{0, 1}) == 1);
  assert(dist2(Point{0, 0}, Point{3, 4}) == 25);
  assert(intersect(Point{0, 0}, Point{2, 2}, Point{0, 2}, Point{2, 0}));
  assert(!intersect(Point{0, 0}, Point{1, 1}, Point{2, 2}, Point{3, 3}));
  assert(!intersect(Point{0, 0}, Point{2, 0}, Point{1, 0}, Point{1, 5}));  // touching is not crossing
  assert(!intersect(Point{0, 0}, Point{1, 0}, Point{0, 1}, Point{1, 1}));
  assert((Point{1, 2} < Point{1, 3}) && (Point{0, 9} < Point{1, 0}));

  // bsearch: both directions
  rep(it, 2000){
    ll th = rnd(-50, 50);
    assert(bsearch(-100, 100, [&](ll x){ return x <= th; }) == th);
    assert(bsearch(100, -100, [&](ll x){ return x >= th; }) == th);
  }

  ll a, b; cin >> a >> b;
  cout << a + b << "\n";
}
