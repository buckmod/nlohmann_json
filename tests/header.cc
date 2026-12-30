#include <nlohmann/json_fwd.hpp>
#include <nlohmann/json.hpp>

struct Point {
    int x;
    int y;
};

NLOHMANN_DEFINE_TYPE_NON_INTRUSIVE(Point, x, y)

int main() {
    const nlohmann::json doc = Point{3, 4};
    const auto bytes = nlohmann::json::to_cbor(doc);
    const auto point = nlohmann::json::from_cbor(bytes).get<Point>();
    return point.x == 3 && point.y == 4 ? 0 : 1;
}
