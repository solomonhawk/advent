pub type Vec2D =
  #(Int, Int)

pub fn dist_2d(from x: Vec2D, to y: Vec2D) -> Vec2D {
  #(x.0 - y.0, x.1 - y.1)
}
