from pathlib import Path
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    Flowable,
    KeepTogether,
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "output" / "pdf" / "calculus_100_question_practice.pdf"
OUTPUT.parent.mkdir(parents=True, exist_ok=True)

FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")
pdfmetrics.registerFont(TTFont("DejaVu", str(FONT_DIR / "DejaVuSans.ttf")))
pdfmetrics.registerFont(TTFont("DejaVu-Bold", str(FONT_DIR / "DejaVuSans-Bold.ttf")))
pdfmetrics.registerFontFamily(
    "DejaVu", normal="DejaVu", bold="DejaVu-Bold", italic="DejaVu", boldItalic="DejaVu-Bold"
)

NAVY = colors.HexColor("#132A43")
TEAL = colors.HexColor("#087E8B")
CYAN = colors.HexColor("#22B8CF")
INK = colors.HexColor("#243447")
MUTED = colors.HexColor("#65758B")
PALE = colors.HexColor("#F2F7FA")
PALE_BLUE = colors.HexColor("#E7F5F8")
GOLD = colors.HexColor("#E7A83E")
WHITE = colors.white

SECTIONS = [
    {
        "code": "13.8",
        "title": "Extrema of Functions of Two Variables",
        "scope": "Critical points, the second partial derivative test, saddle points, and absolute extrema on closed regions.",
        "items": [
            ("Completing squares; absolute extrema", "Find the absolute extrema of f(x,y) = x² + y² − 4x + 6y + 1 on the whole plane. State where each occurs, or say if one does not exist.", "Global minimum −12 at (2, −3); no maximum."),
            ("Completing squares; absolute extrema", "Find the absolute maximum and minimum of f(x,y) = −2x² − 4y² + 8x − 8y + 1 on ℝ².", "Maximum 13 at (2, −1); no minimum."),
            ("Classifying a critical point with the Hessian test", "Find and classify the critical point(s) of f(x,y) = x² + xy + y² − 3x + 6y. Give the function value there.", "At (4, −5), f = −21; local and global minimum."),
            ("Recognizing a saddle point", "Classify the critical point at (0,0) for f(x,y) = x² − y².", "Saddle point."),
            ("When the second derivative test is inconclusive", "For f(x,y) = x⁴ + y⁴, classify (0,0). Explain why the second derivative test does not decide the classification.", "Absolute/local minimum 0; Hessian determinant and second derivatives are all 0 at the origin, so the test is inconclusive."),
            ("Testing behavior along paths", "For f(x,y) = x³ + y³, classify the critical point (0,0). Use two paths through the point to justify your answer.", "Saddle: along y = x values change sign with x; along y = −x the function is 0."),
            ("Absolute extrema on a rectangle", "Find the absolute minimum and maximum of f(x,y) = x² + 2y² on [−1,2] × [−2,1]. Include points where they occur.", "Minimum 0 at (0,0); maximum 12 at (2, −2)."),
            ("Absolute extrema on a closed rectangle", "Find the absolute extrema of f(x,y) = xy on [0,2] × [0,3].", "Minimum 0 along x = 0 or y = 0; maximum 6 at (2,3)."),
            ("Second partial derivative test", "At a critical point of f, suppose fₓₓ = 4, fᵧᵧ = 1, and fₓᵧ = 3. Compute D = fₓₓfᵧᵧ − (fₓᵧ)² and classify the point.", "D = −5 < 0, so it is a saddle point."),
        ],
    },
    {
        "code": "13.6",
        "title": "Directional Derivatives and Gradients",
        "scope": "Directional rates of change, unit direction vectors, gradients, maximum increase, and temperature applications.",
        "items": [
            ("Directional derivative from a vector", "For f(x,y) = x²y + 3y, find the directional derivative at P = (1,2) in the direction of v = (3,4).", "∇f(1,2) = (4,4), u = (3/5,4/5); Dᵤf = 28/5."),
            ("Directional derivative from an angle", "For f(x,y) = e^(x+y), find the directional derivative at (0,0) in the direction θ = π/3, measured from the positive x-axis.", "∇f = (1,1), u = (1/2, √3/2); derivative = (1 + √3)/2."),
            ("Directional derivative with a negative rate", "For f(x,y) = x² + 4y², compute the directional derivative at (1,−1) in the direction v = (−2,1).", "∇f = (2,−8), u = (−2,1)/√5; derivative = −12/√5."),
            ("Direction from one point to another", "Let f(x,y) = x² + xy. Find the rate of change at P = (1,2) toward Q = (4,6).", "∇f(P) = (4,1), unit direction PQ = (3/5,4/5); rate = 16/5."),
            ("Maximum directional derivative", "For f(x,y) = x² + y², find the greatest rate of increase at (3,4) and the direction in which it occurs.", "Maximum rate 10; direction (3/5,4/5)."),
            ("Gradient of a logarithmic function", "For f(x,y) = ln(x + y), find the maximum directional derivative at (1,1), and give its direction.", "∇f = (1/2,1/2); maximum rate 1/√2 in direction (1/√2,1/√2)."),
            ("Gradient in three variables", "For F(x,y,z) = xyz + z² at (1,2,1), find ∇F, the directional derivative toward v = (2,−1,2), and the maximum directional derivative.", "∇F = (2,1,4); derivative toward v = 11/3; maximum rate √21."),
            ("Directional derivative at a stationary point", "For f(x,y) = x² + y², find the directional derivative at (0,0) in an arbitrary unit direction u = (a,b), where a² + b² = 1.", "0 in every direction because ∇f(0,0) = (0,0)."),
            ("Temperature gradient and steepest increase", "A temperature field is T(x,y) = 100 − 2x² − y². At (1,2), find the direction of steepest increase and its rate per unit distance.", "∇T = (−4,−4); direction (−1/√2,−1/√2); rate 4√2."),
        ],
    },
    {
        "code": "13.4",
        "title": "Differentials",
        "scope": "Total differentials, estimated changes, linear approximation, and differentiability at a point.",
        "items": [
            ("Total differential in two variables", "Find dz for z = x²y + sin(xy).", "dz = (2xy + y cos(xy)) dx + (x² + x cos(xy)) dy."),
            ("Total differential in three variables", "Find dw for w = e^(xz) + y²z.", "dw = ze^(xz) dx + 2yz dy + (xe^(xz) + y²) dz."),
            ("Estimating a change with a differential", "Use differentials to estimate the change in f(x,y) = x/y when (x,y) changes from (2,4) by dx = 0.02 and dy = −0.1.", "df ≈ 0.0175."),
            ("Linear approximation of a radial function", "Use the differential of f(x,y) = √(x² + y²) at (3,4) to estimate the change when dx = 0.03 and dy = −0.02.", "df ≈ 0.002."),
            ("Differential estimate versus actual change", "For f(x,y) = x² + y² at (4,3), use dx = 0.02 and dy = −0.03. Find df and the exact change Δf.", "df = −0.02; Δf = −0.0187."),
            ("Error propagation for a cylinder", "A cylinder has radius r = 2 and height h = 5. Estimate the volume change when dr = 0.01 and dh = −0.03, using V = πr²h.", "dV = 0.08π cubic units."),
            ("Partial derivatives do not guarantee differentiability", "Define f(x,y) = xy/√(x²+y²) away from (0,0), and f(0,0) = 0. Show both first partial derivatives exist at the origin, then use y = x to show f is not differentiable there.", "fₓ(0,0) = fᵧ(0,0) = 0, but along y = x, f(x,x)/√(x²+x²) = 1/2, not 0; not differentiable."),
            ("Relative error from a differential", "For a circle of radius 3, estimate the area change when the radius increases by 0.02. Also estimate the relative area error.", "dA = 0.12π; relative change dA/A ≈ 0.01333, or 1.33%."),
        ],
    },
    {
        "code": "13.3",
        "title": "Partial Derivatives",
        "scope": "First and higher-order partial derivatives, mixed partials, tangent-plane slopes, and a differential equation check.",
        "items": [
            ("First partial derivatives; product and chain rules", "Find fₓ and fᵧ for f(x,y) = x³y² + e^(xy).", "fₓ = 3x²y² + ye^(xy); fᵧ = 2x³y + xe^(xy)."),
            ("First partial derivatives of a logarithm", "Find both first partial derivatives of f(x,y) = ln(x² + 2y²).", "fₓ = 2x/(x²+2y²); fᵧ = 4y/(x²+2y²)."),
            ("Partial derivatives in three variables", "For F(x,y,z) = x²y + yz³, find Fₓ, Fᵧ, and F_z.", "Fₓ = 2xy; Fᵧ = x² + z³; F_z = 3yz²."),
            ("Evaluating partial derivatives at a point", "For f(x,y) = xeʸ + y cos x, evaluate fₓ and fᵧ at (0, ln 2).", "fₓ(0,ln 2) = 2; fᵧ(0,ln 2) = 1."),
            ("Second-order pure partial derivatives", "For f(x,y) = x²y³ + sin(xy), find fₓₓ and fᵧᵧ.", "fₓₓ = 2y³ − y² sin(xy); fᵧᵧ = 6x²y − x² sin(xy)."),
            ("Equality of mixed partial derivatives", "For f(x,y) = x²y³, compute fₓᵧ and fᵧₓ and compare them.", "Both equal 6xy²."),
            ("Third-order mixed partial derivative", "For f(x,y,z) = x²yz³, find fₓᵧ𝓏.", "fₓᵧ𝓏 = 6xz²."),
            ("Partial derivatives as tangent-plane slopes", "For z = x² − 3xy + 2y², find the two tangent-plane slopes zₓ and zᵧ at (1,−1).", "zₓ = 5; zᵧ = −7."),
            ("Partial derivatives and Laplace's equation", "Verify that u(x,y) = eˣ cos y satisfies the two-dimensional Laplace equation uₓₓ + uᵧᵧ = 0.", "uₓₓ = eˣ cos y and uᵧᵧ = −eˣ cos y; their sum is 0."),
        ],
    },
    {
        "code": "13.1",
        "title": "Introduction to Functions of Several Variables",
        "scope": "Function notation, domains, deciding whether a surface defines z as a function, graphs, level curves, and level surfaces.",
        "items": [
            ("Evaluating a function of three variables", "Evaluate f(x,y,z) = x² + y − z at (1,−2,3).", "−4."),
            ("Domain from a square root", "Find the domain of f(x,y) = √(9 − x² − 4y²), and describe its boundary.", "x² + 4y² ≤ 9; the boundary is an ellipse."),
            ("Domain from a logarithm", "Find and sketch the domain of f(x,y) = ln(y − x²).", "y > x²: the region strictly above the parabola y = x²."),
            ("Testing whether an implicit surface is a function", "Does x² + y² + z² = 4 define z as a single-valued function of x and y over the disk x² + y² ≤ 4? Explain.", "No: generally z = ±√(4 − x² − y²), giving two z-values."),
            ("Intercepts and graph of a plane", "For z = 4 − x − 2y, find its three coordinate-axis intercepts.", "(4,0,0), (0,2,0), and (0,0,4)."),
            ("Level curves of a quadratic function", "Describe the level curves f(x,y) = c for f(x,y) = x² + 4y² when c = 0, 4, and 16.", "Ellipses x² + 4y² = c; at c = 0 a point, and at c = 4 or 16 ellipses with semiaxes (√c, √c/2)."),
            ("Level surfaces of a three-variable function", "Identify the level surfaces F(x,y,z) = c for F = x² + y² + z² at c = 1 and c = 9.", "Spheres centered at the origin with radii 1 and 3."),
            ("Graph and level curves of a surface", "Describe the graph and level curves of z = 3 − x² − y². Give the highest point and the equation of the level curve z = c.", "Downward-opening circular paraboloid; maximum at (0,0,3); level curve x² + y² = 3 − c for c ≤ 3."),
        ],
    },
    {
        "code": "11.5",
        "title": "Lines and Planes in Space",
        "scope": "Vector and symmetric equations of lines, plane equations, intersections, angles, parallel planes, and point-to-plane distance.",
        "items": [
            ("Line through a point with a direction vector", "Write parametric and symmetric equations for the line through (1,−2,0) with direction vector (2,1,−3).", "(x,y,z) = (1,−2,0) + t(2,1,−3); (x−1)/2 = (y+2)/1 = z/(−3)."),
            ("Line through two points", "Write parametric equations for the line through A = (0,1,2) and B = (3,−1,5).", "x = 3t, y = 1 − 2t, z = 2 + 3t."),
            ("Plane from a point and a normal vector", "Find the equation of the plane through (2,0,−1) with normal vector (3,−2,4).", "3x − 2y + 4z = 2."),
            ("Plane through three intercepts", "Find the plane through (1,0,0), (0,1,0), and (0,0,1).", "x + y + z = 1."),
            ("Intersection of a line and a plane", "Find where the line (x,y,z) = (1,0,2) + t(1,1,−1) meets the plane x + 2y + z = 5.", "At t = 1, the point is (2,1,1)."),
            ("Angle between two lines", "Find the acute angle between lines with direction vectors (1,2,2) and (2,1,2).", "cos θ = 8/9, so θ = arccos(8/9)."),
            ("Parallel or identical planes", "Determine whether 2x − y + 2z = 5 and 4x − 2y + 4z = 12 are parallel, identical, or intersecting.", "Parallel and distinct: normals are parallel, but doubling the first right side would give 10, not 12."),
            ("Distance from a point to a plane", "Find the distance from P = (1,2,2) to the plane 2x − 2y + z − 3 = 0.", "Distance = |2−4+2−3|/√(4+4+1) = 1."),
        ],
    },
    {
        "code": "11.1",
        "title": "Vectors in the Plane",
        "scope": "Components, magnitude, unit vectors, vector operations, dot products, angles, forces, velocity, and projection.",
        "items": [
            ("Components, magnitude, and unit vector", "Let A = (−2,1) and B = (3,5). Find vector AB, its magnitude, and a unit vector in its direction.", "AB = (5,4), |AB| = √41, unit vector = (5/√41, 4/√41)."),
            ("Linear combinations of vectors", "For u = (3,−2) and v = (−1,4), find 2u − 3v and its magnitude.", "(9,−16), magnitude √337."),
            ("Unit-vector notation", "Write the vector from the origin to (4,−7) in i,j notation. Find its length and a unit vector in the same direction.", "4i − 7j; length √65; unit vector (4/√65)i − (7/√65)j."),
            ("Angle from a dot product", "Find the angle between u = (2,1) and v = (1,3).", "θ = π/4, or 45°."),
            ("Resultant force", "A 6-newton force acts east and an 8-newton force acts north. Find the resultant vector, magnitude, and direction measured north of east.", "(6,8) N, magnitude 10 N, angle arctan(4/3) north of east."),
            ("Relative velocity", "A boat's velocity relative to the water is (4,−1) km/h and the current is (−1,2) km/h. Find its velocity relative to shore, speed, and heading angle from the positive x-axis.", "(3,1) km/h, speed √10 km/h, angle arctan(1/3)."),
            ("Vector from magnitude and direction", "Write a vector of magnitude 5 pointing at 120° from the positive x-axis in component form.", "(−5/2, 5√3/2)."),
            ("Projection onto a unit direction", "Find the scalar and vector projections of u = (3,4) onto the unit vector v = (1/√2,1/√2).", "Scalar projection 7/√2; vector projection (7/2,7/2)."),
        ],
    },
    {
        "code": "14.1",
        "title": "Iterated Integrals and Area in the Plane",
        "scope": "Evaluating iterated integrals, interpreting integration bounds, finding area, handling an improper integral, and reversing order.",
        "items": [
            ("Integrating with respect to y", "Evaluate ∫₀² (3x + 2y) dy, treating x as a constant.", "6x + 4."),
            ("Evaluating a double iterated integral", "Evaluate ∫₀² ∫₁³ (x + 2y) dy dx.", "20."),
            ("Iterated integral over a triangular region", "Evaluate ∫₀¹ ∫₀ˣ y² dy dx.", "1/12."),
            ("Improper iterated integral over an unbounded region", "Evaluate ∫₁^∞ ∫₀^∞ e^(−x−y) dy dx. State whether it converges.", "Converges; value 1."),
            ("Area from a double integral", "Use an iterated integral to find the area of the region 0 ≤ x ≤ 2, 0 ≤ y ≤ x.", "Area = ∫₀² x dx = 2."),
            ("Area under a parabola", "Find the area between y = 4 − x² and the x-axis from x = −2 to x = 2 using a definite integral.", "32/3 square units."),
            ("Reversing the order of integration", "Reverse the order for the region described by 0 ≤ x ≤ 1 and x² ≤ y ≤ 1. Give the new bounds for dx dy.", "0 ≤ y ≤ 1 and 0 ≤ x ≤ √y."),
            ("Area of a quarter disk", "Set up and evaluate an iterated integral for the area in the first quadrant inside x² + y² ≤ 1, integrating first with respect to x.", "∫₀¹∫₀^√(1−y²) dx dy = π/4."),
            ("Reversing order to evaluate an integral", "Evaluate ∫₀¹ ∫ₓ¹ e^(y²) dy dx by reversing the order of integration.", "(e − 1)/2."),
        ],
    },
    {
        "code": "13.5",
        "title": "Chain Rules for Functions of Several Variables",
        "scope": "One-parameter and multi-parameter chain rules, polar substitution, and implicit differentiation.",
        "items": [
            ("Chain rule with one parameter", "Let w = x²y + eʸ, where x = t² and y = 1 + t. Find dw/dt at t = 0.", "e."),
            ("Chain rule with a trigonometric composite", "Let w = sin(xy), x = cos t, and y = t². Find dw/dt at t = 1.", "cos(cos 1)(2 cos 1 − sin 1)."),
            ("Chain rule under polar substitution", "If f(x,y) = x² + y² and x = r cos θ, y = r sin θ, find fᵣ and fθ.", "fᵣ = 2r; fθ = 0."),
            ("Two-parameter substitution", "For z = x² + y² + xy, with x = s + t and y = s − t, rewrite z in s,t and find zₛ and zₜ at (s,t) = (1,2).", "z = 3s² + t²; zₛ = 6, zₜ = 4."),
            ("Implicit partial derivatives", "If x² + y² + z² = 9 defines z locally as a function of x and y near (1,2,2), find zₓ and zᵧ there.", "zₓ = −1/2; zᵧ = −1."),
            ("Related rates for distance between moving points", "At time t, P(t) = (t,t²) and Q(t) = (2t,3−t). Find the rate of change of the distance PQ at t = 1.", "−√2 distance units per unit time."),
            ("Chain rule with two parameters and three substitutions", "Let w = xyz, x = s + t, y = s − t, z = st. Find wₛ and wₜ at (s,t) = (1,2).", "wₛ = −2; wₜ = −11."),
            ("Implicit chain rule", "The equation z² + xz + y = 0 defines z = z(x,y) near (1,−2,1). Find zₓ and zᵧ at that point.", "zₓ = −1/3; zᵧ = −1/3."),
        ],
    },
    {
        "code": "5.6",
        "title": "Indeterminate Forms and L’Hôpital’s Rule",
        "scope": "Recognizing indeterminate forms, applying L’Hôpital’s Rule to 0/0 and ∞/∞, and converting products or powers first.",
        "items": [
            ("0/0 form; L’Hôpital’s Rule", "Evaluate lim x→0 (e^(2x) − 1)/sin(3x). State the indeterminate form before applying the rule.", "0/0; limit = 2/3."),
            ("∞/∞ form; leading growth rates", "Evaluate lim x→∞ (5x² − 3x + 1)/(2x² + 4).", "∞/∞; limit = 5/2."),
            ("Higher-order 0/0 form", "Evaluate lim x→0 (tan x − x)/x³. Show enough applications of L’Hôpital’s Rule to reach a determinate limit.", "1/3."),
            ("0/0 form with a logarithm", "Evaluate lim x→0 ln(1 + 4x)/sin(2x).", "2."),
            ("Converting a product into a quotient", "Evaluate lim x→0⁺ x ln x by rewriting the product as a quotient before using L’Hôpital’s Rule.", "0."),
            ("Comparing exponential and polynomial growth", "Evaluate lim x→∞ x/eˣ using L’Hôpital’s Rule.", "0."),
            ("Second-order cancellation", "Evaluate lim x→0 (eˣ − 1 − x)/x².", "1/2."),
            ("Converting a 1^∞ form", "Evaluate lim x→0⁺ (1 + 3x)^(2/x). Identify the indeterminate form and take logarithms first.", "1^∞ form; limit = e⁶."),
        ],
    },
    {
        "code": "5.5",
        "title": "Bases Other Than e and Applications",
        "scope": "Logarithms with other bases, exponential derivatives and integrals, logarithmic differentiation, and growth or decay models.",
        "items": [
            ("Solving a logarithmic equation", "Solve log₃(x − 1) = 2, and check that your answer is in the logarithm's domain.", "x = 10."),
            ("Derivative of an exponential and a common logarithm base", "Differentiate y = 5^(2x) + log₃ x.", "y′ = 2 ln(5)·5^(2x) + 1/(x ln 3)."),
            ("Integrating exponentials with different bases", "Find ∫(2ˣ + 3^(−x)) dx.", "2ˣ/ln 2 − 3^(−x)/ln 3 + C."),
            ("Continuous compound growth and instantaneous rate", "An account follows A(t) = 1000e^(0.04t). Find its instantaneous growth rate when t = 5 years.", "A′(5) = 40e^0.2 currency units per year."),
            ("Periodic compound interest", "A principal of $1200 earns 6% annual interest compounded monthly. Write the balance after 3 years and calculate its approximate value.", "$1200(1 + 0.06/12)^36 ≈ $1,436.02."),
            ("Half-life exponential decay", "A sample starts at 80 mg and has a half-life of 6 hours. Write Q(t), then find when 10 mg remains.", "Q(t) = 80(1/2)^(t/6); 10 mg remains after 18 hours."),
            ("Logarithm rules for a base other than e", "Evaluate log₄ 8 + log₄ 2 without a calculator.", "2."),
            ("Logarithmic differentiation", "Use logarithmic differentiation to find dy/dx for y = xˣ, x > 0.", "y′ = xˣ(ln x + 1)."),
        ],
    },
    {
        "code": "8.8",
        "title": "Improper Integrals",
        "scope": "Infinite intervals, unbounded integrands, convergence tests, p-integrals, comparison, and area or probability applications.",
        "items": [
            ("Unbounded integrand at an endpoint", "Determine whether ∫₀¹ 1/√x dx converges. If it does, evaluate it as an improper integral.", "Converges; value = 2."),
            ("Infinite interval with a power", "Evaluate ∫₁^∞ 3/x⁴ dx and state whether it converges.", "Converges; value = 1."),
            ("The harmonic integral", "Determine whether ∫₁^∞ 1/x dx converges or diverges. Justify with an antiderivative or the p-test.", "Diverges."),
            ("p-test at infinity and near zero", "For which values of p does ∫₁^∞ x^(−p) dx converge? For which values does ∫₀¹ x^(−p) dx converge?", "At infinity: p > 1. Near zero: p < 1."),
            ("Comparison with an integrable function", "Determine convergence and evaluate ∫₁^∞ 1/(x² + 1) dx.", "Converges; value = π/4."),
            ("Area over an unbounded interval", "Find the area under y = e^(−x) for x ≥ 0 using an improper integral.", "1 square unit."),
            ("Improper integral as a probability", "For t ≥ 0, let f(t) = 2e^(−2t). Verify it is a probability density, then find P(0 ≤ t ≤ (ln 2)/2).", "Total integral is 1; probability = 1/2."),
            ("True or false: p-integrals depend on the endpoint", "Decide whether each statement is true or false: (a) ∫₁^∞ x^(−1.2) dx converges; (b) ∫₀¹ x^(−1.2) dx converges. Explain using the p-test.", "(a) True because p > 1 at infinity. (b) False because p ≥ 1 near zero."),
        ],
    },
]


styles = getSampleStyleSheet()
styles.add(ParagraphStyle(
    name="CoverTitle", fontName="DejaVu-Bold", fontSize=28, leading=34,
    textColor=NAVY, alignment=TA_LEFT, spaceAfter=10,
))
styles.add(ParagraphStyle(
    name="CoverSubtitle", fontName="DejaVu", fontSize=12, leading=18,
    textColor=MUTED, spaceAfter=14,
))
styles.add(ParagraphStyle(
    name="BodyCustom", fontName="DejaVu", fontSize=9.3, leading=13.2,
    textColor=INK, spaceAfter=5,
))
styles.add(ParagraphStyle(
    name="SectionTitle", fontName="DejaVu-Bold", fontSize=19, leading=23,
    textColor=NAVY, spaceAfter=3,
))
styles.add(ParagraphStyle(
    name="SectionCode", fontName="DejaVu-Bold", fontSize=9.5, leading=12,
    textColor=TEAL, spaceAfter=4, uppercase=True,
))
styles.add(ParagraphStyle(
    name="Scope", fontName="DejaVu", fontSize=9, leading=12.5,
    textColor=MUTED, spaceAfter=12,
))
styles.add(ParagraphStyle(
    name="QuestionLabel", fontName="DejaVu-Bold", fontSize=7.5, leading=9,
    textColor=TEAL, spaceAfter=3,
))
styles.add(ParagraphStyle(
    name="QuestionBody", fontName="DejaVu", fontSize=9.1, leading=12.2,
    textColor=INK,
))
styles.add(ParagraphStyle(
    name="SmallNote", fontName="DejaVu", fontSize=8.1, leading=11.2,
    textColor=MUTED,
))
styles.add(ParagraphStyle(
    name="MapCell", fontName="DejaVu", fontSize=8, leading=11,
    textColor=INK,
))
styles.add(ParagraphStyle(
    name="MapHeader", fontName="DejaVu-Bold", fontSize=8.5, leading=11,
    textColor=WHITE,
))
styles.add(ParagraphStyle(
    name="Answer", fontName="DejaVu", fontSize=7.8, leading=10.4,
    textColor=INK,
))
styles.add(ParagraphStyle(
    name="AnswerHeader", fontName="DejaVu-Bold", fontSize=8.2, leading=10.5,
    textColor=NAVY,
))


class QuestionCard(Flowable):
    def __init__(self, number, topic, question):
        super().__init__()
        self.number = number
        self.topic = topic
        self.question = question
        self.width = 0
        self.height = 0

    def wrap(self, availWidth, availHeight):
        self.width = availWidth
        inner_width = availWidth - 27
        self.label = Paragraph(
            f"Q{self.number:03d}  ·  {escape(self.topic).upper()}", styles["QuestionLabel"]
        )
        self.body = Paragraph(escape(self.question), styles["QuestionBody"])
        _, label_h = self.label.wrap(inner_width - 10, availHeight)
        _, body_h = self.body.wrap(inner_width - 10, availHeight)
        self.label_h = label_h
        self.body_h = body_h
        self.height = 7 + label_h + 3 + body_h + 7
        return self.width, self.height

    def draw(self):
        c = self.canv
        c.setFillColor(PALE)
        c.roundRect(0, 0, self.width, self.height, 5, stroke=0, fill=1)
        c.setFillColor(CYAN)
        c.roundRect(0, 0, 3, self.height, 1.5, stroke=0, fill=1)
        self.label.drawOn(c, 12, self.height - 7 - self.label_h)
        self.body.drawOn(c, 12, 7)


def draw_page(canvas, doc):
    canvas.saveState()
    width, height = letter
    if doc.page > 1:
        canvas.setStrokeColor(colors.HexColor("#D8E4EA"))
        canvas.setLineWidth(0.55)
        canvas.line(doc.leftMargin, height - 34, width - doc.rightMargin, height - 34)
        canvas.setFont("DejaVu-Bold", 7.4)
        canvas.setFillColor(TEAL)
        canvas.drawString(doc.leftMargin, height - 25, "CALCULUS  ·  100-QUESTION PRACTICE")
        canvas.setFont("DejaVu", 7.4)
        canvas.setFillColor(MUTED)
        canvas.drawRightString(width - doc.rightMargin, 25, f"Page {doc.page}")
        canvas.line(doc.leftMargin, 34, width - doc.rightMargin, 34)
    canvas.restoreState()


doc = SimpleDocTemplate(
    str(OUTPUT), pagesize=letter,
    rightMargin=0.67 * inch, leftMargin=0.67 * inch,
    topMargin=0.64 * inch, bottomMargin=0.62 * inch,
    title="Calculus: 100-Question Practice Set",
    author="Original practice questions prepared for HackerRoot project owner",
    subject="Practice across twelve requested Larson and Edwards calculus sections",
)

story = []
story.append(Spacer(1, 0.46 * inch))
story.append(Paragraph("CALCULUS<br/>100-QUESTION PRACTICE", styles["CoverTitle"]))
story.append(Paragraph(
    "A topic-labeled review set across the twelve sections you listed, with a compact answer key for checking your work.",
    styles["CoverSubtitle"],
))
badge = Table(
    [[Paragraph("100 ORIGINAL QUESTIONS", ParagraphStyle(
        "Badge", fontName="DejaVu-Bold", fontSize=10, leading=14, textColor=WHITE
    )), Paragraph("12 SECTIONS", ParagraphStyle(
        "Badge2", fontName="DejaVu-Bold", fontSize=10, leading=14, textColor=WHITE
    )), Paragraph("ANSWER KEY INCLUDED", ParagraphStyle(
        "Badge3", fontName="DejaVu-Bold", fontSize=10, leading=14, textColor=WHITE
    ))]],
    colWidths=[doc.width / 3] * 3,
)
badge.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, -1), NAVY),
    ("BACKGROUND", (1, 0), (1, 0), TEAL),
    ("BACKGROUND", (2, 0), (2, 0), colors.HexColor("#24546D")),
    ("ALIGN", (0, 0), (-1, -1), "CENTER"),
    ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
    ("TOPPADDING", (0, 0), (-1, -1), 10),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 10),
    ("BOX", (0, 0), (-1, -1), 0, WHITE),
]))
story.append(badge)
story.append(Spacer(1, 20))
story.append(Paragraph("How to use this set", ParagraphStyle(
    "UseHeading", fontName="DejaVu-Bold", fontSize=13, leading=17, textColor=NAVY, spaceAfter=6
)))
for line in [
    "Each problem begins with a <b>topic label</b> so you can identify the skill or method being practiced.",
    "Work the questions before checking the answer key at the end. The key gives final results and short reasoning cues.",
    "Questions are newly written for practice and are organized in the same section order you supplied.",
]:
    story.append(Paragraph("•  " + line, styles["BodyCustom"]))
story.append(Spacer(1, 12))
story.append(Paragraph("Section map", ParagraphStyle(
    "MapHeading", fontName="DejaVu-Bold", fontSize=13, leading=17, textColor=NAVY, spaceAfter=7
)))
map_rows = [[Paragraph("SECTION", styles["MapHeader"]), Paragraph("TOPICS", styles["MapHeader"]), Paragraph("Q", styles["MapHeader"])]]
q_number = 1
for section in SECTIONS:
    count = len(section["items"])
    topics = section["title"]
    map_rows.append([
        Paragraph(escape(section["code"]), styles["MapCell"]),
        Paragraph(escape(topics), styles["MapCell"]),
        Paragraph(str(count), styles["MapCell"]),
    ])
    q_number += count
map_table = Table(map_rows, colWidths=[0.8 * inch, doc.width - 1.2 * inch, 0.4 * inch], repeatRows=1)
map_table.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, 0), NAVY),
    ("ROWBACKGROUNDS", (0, 1), (-1, -1), [WHITE, PALE]),
    ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#D8E4EA")),
    ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
    ("ALIGN", (2, 0), (2, -1), "CENTER"),
    ("LEFTPADDING", (0, 0), (-1, -1), 7),
    ("RIGHTPADDING", (0, 0), (-1, -1), 7),
    ("TOPPADDING", (0, 0), (-1, -1), 4),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
]))
story.append(map_table)
story.append(Spacer(1, 8))
story.append(Paragraph(
    "Section topics follow the section titles in Larson and Edwards, <i>Calculus</i>, 12th edition. The problems in this packet are original practice questions, not copied textbook exercises.",
    styles["SmallNote"],
))

number = 1
for section in SECTIONS:
    story.append(PageBreak())
    story.append(Paragraph(f"SECTION {escape(section['code'])}", styles["SectionCode"]))
    story.append(Paragraph(escape(section["title"]), styles["SectionTitle"]))
    story.append(Paragraph(escape(section["scope"]), styles["Scope"]))
    for topic, question, _answer in section["items"]:
        story.append(QuestionCard(number, topic, question))
        story.append(Spacer(1, 6))
        number += 1

story.append(PageBreak())
story.append(Paragraph("ANSWER KEY", styles["SectionTitle"]))
story.append(Paragraph(
    "Use these results to check your work. For calculation questions, compare intermediate steps as well as the final value.",
    styles["Scope"],
))
number = 1
for section in SECTIONS:
    answer_heading = Paragraph(
        f"SECTION {escape(section['code'])}  ·  {escape(section['title'])}",
        styles["SectionCode"],
    )
    answers = []
    for topic, _question, answer in section["items"]:
        answers.append(Paragraph(f"<b>Q{number:03d}.</b> {escape(answer)}", styles["Answer"]))
        number += 1
    rows = []
    for i in range(0, len(answers), 2):
        left = answers[i]
        right = answers[i + 1] if i + 1 < len(answers) else ""
        rows.append([left, right])
    answer_table = Table(rows, colWidths=[doc.width / 2 - 5, doc.width / 2 - 5], hAlign="LEFT")
    answer_table.setStyle(TableStyle([
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 5),
        ("RIGHTPADDING", (0, 0), (-1, -1), 7),
        ("TOPPADDING", (0, 0), (-1, -1), 3),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 3),
        ("LINEBEFORE", (1, 0), (1, -1), 0.4, colors.HexColor("#D8E4EA")),
    ]))
    story.append(KeepTogether([answer_heading, answer_table, Spacer(1, 7)]))

doc.build(story, onFirstPage=draw_page, onLaterPages=draw_page)
total = sum(len(section["items"]) for section in SECTIONS)
print(f"Created {OUTPUT}")
print(f"Question count: {total}")
print(f"Section count: {len(SECTIONS)}")
