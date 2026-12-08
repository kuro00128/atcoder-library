#define PROBLEM "https://onlinejudge.u-aizu.ac.jp/problems/DSL_1_B"
#include "base.hpp"
#include "../lib/weighted_unionfind.hpp"

int main(){
  ll n, q; cin >> n >> q;
  UnionFind<ll> uf(n);
  rep(i, q){
    ll t, x, y; cin >> t >> x >> y;
    if(t == 0){
      ll z; cin >> z;
      uf.merge(x, y, z);
    }else{
      if(uf.issame(x, y)) cout << uf.diff(x, y) << "\n";
      else cout << "?\n";
    }
  }
}
