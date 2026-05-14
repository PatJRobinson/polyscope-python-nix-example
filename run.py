import numpy as np
import polyscope as ps


# Initialize polyscope
ps.init()

# Optional: make the scene a bit nicer
ps.set_ground_plane_mode("shadow_only")


# ---------------------------------------------------------------------
# Point cloud: random points on/near a sphere
# ---------------------------------------------------------------------

n_points = 300

dirs = np.random.normal(size=(n_points, 3))
dirs /= np.linalg.norm(dirs, axis=1, keepdims=True)

radii = 1.4 + 0.08 * np.random.randn(n_points, 1)
my_points = dirs * radii

ps.register_point_cloud("my points", my_points)


# ---------------------------------------------------------------------
# Mesh: wavy grid surface z = f(x, y)
# ---------------------------------------------------------------------

grid_n = 50

x = np.linspace(-1.5, 1.5, grid_n)
y = np.linspace(-1.5, 1.5, grid_n)
xx, yy = np.meshgrid(x, y)

zz = 0.35 * np.sin(3 * xx) * np.cos(3 * yy)

verts = np.column_stack([
    xx.ravel(),
    yy.ravel(),
    zz.ravel(),
])

faces = []

for i in range(grid_n - 1):
    for j in range(grid_n - 1):
        v00 = i * grid_n + j
        v01 = i * grid_n + j + 1
        v10 = (i + 1) * grid_n + j
        v11 = (i + 1) * grid_n + j + 1

        # Two triangles per grid square
        faces.append([v00, v10, v11])
        faces.append([v00, v11, v01])

faces = np.array(faces)

mesh = ps.register_surface_mesh(
    "my mesh",
    verts,
    faces,
    smooth_shade=True,
)


# ---------------------------------------------------------------------
# Scalar quantity on vertices
# ---------------------------------------------------------------------

# One scalar per vertex. Here we use height.
vertex_scalar = zz.ravel()

mesh.add_scalar_quantity(
    "height scalar",
    vertex_scalar,
    defined_on="vertices",
    cmap="blues",
    enabled=True,
)


# ---------------------------------------------------------------------
# Vector quantity on faces
# ---------------------------------------------------------------------

# One vector per face. Here we point roughly outward from each face center.
face_centers = verts[faces].mean(axis=1)

face_vectors = np.column_stack([
    face_centers[:, 0],
    face_centers[:, 1],
    0.25 * np.ones(len(face_centers)),
])

# Normalize so the arrows have consistent-ish size
face_vectors /= np.linalg.norm(face_vectors, axis=1, keepdims=True)

mesh.add_vector_quantity(
    "face vectors",
    face_vectors,
    defined_on="faces",
    color=(0.2, 0.5, 0.5),
    enabled=True,
)


# ---------------------------------------------------------------------
# Show UI
# ---------------------------------------------------------------------

ps.show()
