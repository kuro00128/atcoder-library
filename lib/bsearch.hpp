template<class F> ll bsearch(ll ok, ll ng, F f){
  while(abs(ok - ng) > 1){
    ll mid = ok + (ng - ok) / 2;
    if(f(mid)) ok = mid;
    else ng = mid;
  }
  return ok;
}
