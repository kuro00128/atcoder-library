//* added 2026/9/30 *//
struct Point{
  ll x, y;
  Point operator+(const Point &p) const{ return {x + p.x, y + p.y}; }
  Point operator-(const Point &p) const{ return {x - p.x, y - p.y}; }
  Point operator*(ll k) const{ return {x * k, y * k}; }
  bool operator<(const Point &p) const{
    if(x != p.x) return x < p.x;
    else return y < p.y;
  }
};

template<class = void> ll dot(Point a, Point b){ return a.x * b.x + a.y * b.y; }

template<class = void> ll cross(Point a, Point b){ return a.x * b.y - a.y * b.x; }

template<class = void> ll dist2(Point a, Point b){
  ll d_x = a.x - b.x;
  ll d_y = a.y - b.y;
  return d_x * d_x + d_y * d_y;
}
template<class = void> bool intersect(Point A, Point B, Point C, Point D){
  ll c1 = cross(B - A, C - A);
  ll c2 = cross(B - A, D - A);
  ll c3 = cross(D - C, A - C);
  ll c4 = cross(D - C, B - C);
  return ((c1 > 0 and c2 < 0) or (c1 < 0 and c2 > 0)) and ((c3 > 0 and c4 < 0) or (c3 < 0 and c4 > 0));
}
