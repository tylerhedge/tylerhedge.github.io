// Browser wrapper around the visibility-graph planner from TAMU-Robomasters/aimbots-dev.
// The planning itself is done by Viz_Graph.cpp and A_star.h from that repository; build.sh adds one rounding tolerance.
// Those files are licensed under GPL-3.0, and so is this wrapper.
#include <memory>

#include "Viz_Graph.h"

static vector<vector<Point>> polygons;
static std::unique_ptr<VizGraph> graph;
static vector<double> out;

extern "C" {
void reset() { graph.reset(); polygons.clear(); }
void add_polygon() { polygons.emplace_back(); }
void add_corner(double x, double y) { polygons.back().emplace_back(x, y); }
void build() { graph.reset(new VizGraph(constructVizGraph(polygons))); }

// Both calls return a count of points; read x, y pairs from result().
int search(double x1, double y1, double x2, double y2) {
    out.clear();
    for (const Point& p : graph->search(x1, y1, x2, y2)) { out.push_back(p.x); out.push_back(p.y); }
    return out.size() / 2;
}
int edges() {
    out.clear();
    for (auto& entry : graph->pathfinder.neighbors)
        for (Point* p : entry.second)
            if (entry.first < p) for (double v : {entry.first->x, entry.first->y, p->x, p->y}) out.push_back(v);
    return out.size() / 2;
}
int sees(double x1, double y1, double x2, double y2) { return has_LOS(Point(x1, y1), Point(x2, y2), polygons); }
double* result() { return out.data(); }
}
