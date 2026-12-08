#define PROBLEM "https://onlinejudge.u-aizu.ac.jp/problems/DPL_5_E"
#include "base.hpp"
using mint = modint1000000007;
#include "../lib/comb.hpp"

// n balls into k boxes
int main(){
  ll n, k; cin >> n >> k;
  comb_init(2000);
  cout << nCr(k, n).val() << "\n";
}
