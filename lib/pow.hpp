template<class = void> ll ipow(ll x, ll n){
  ll ret = 1;
  while(n > 0){
    if(n & 1) ret *= x;
    n >>= 1;
    if(n > 0) x *= x;
  }
  return ret;
}
template<class = void> ll powmod(ll x, ll n, ll m){
  ll ret = 1 % m;
  x %= m;
  if(x < 0) x += m;
  while(n > 0){
    if(n & 1) ret = ret * x % m;
    x = x * x % m;
    n >>= 1;
  }
  return ret;
}
