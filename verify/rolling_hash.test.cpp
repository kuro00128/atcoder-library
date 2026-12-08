#define PROBLEM "https://judge.yosupo.jp/problem/zalgorithm"
#include "base.hpp"
#include "../lib/rolling_hash.hpp"

int main(){
  string s; cin >> s;
  RollingHash rh(s);
  int n = s.size();
  rep(i, n) cout << lcp(rh, 0, rh, i) << " \n"[i == n - 1];
}
