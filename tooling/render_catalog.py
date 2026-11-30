import bpy
import os
import sys
from mathutils import Vector

root = r"C:\Users\LENOVO\Documents\Soraapp"
out_dir = os.path.join(root, "assets", "catalog")
os.makedirs(out_dir, exist_ok=True)

models = {
    "casaca": "casaca_sora.glb", "hoodie": "polera_customizable.glb",
    "polo": "polo_sora.glb", "camisa": "camisa_sora.glb",
    "pantalon": "pantalon_sora.glb", "short": "short_sora.glb",
    "falda": "falda.glb", "vestido": "vestido.glb",
}

def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()

def clear():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)

for key, filename in models.items():
    clear()
    bpy.ops.import_scene.gltf(filepath=os.path.join(root, "assets", "models", filename))
    mesh_objects = [obj for obj in bpy.context.scene.objects if obj.type == 'MESH' and obj.name != 'Cube']
    if not mesh_objects:
        continue
    points = [obj.matrix_world @ Vector(corner) for obj in mesh_objects for corner in obj.bound_box]
    minimum = Vector(tuple(min(p[i] for p in points) for i in range(3)))
    maximum = Vector(tuple(max(p[i] for p in points) for i in range(3)))
    center = (minimum + maximum) / 2
    size = max(maximum.x - minimum.x, maximum.y - minimum.y, maximum.z - minimum.z)

    scene = bpy.context.scene
    scene.render.engine = 'BLENDER_EEVEE_NEXT'
    scene.render.resolution_x = 560
    scene.render.resolution_y = 680
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.film_transparent = True
    scene.render.filepath = os.path.join(out_dir, f"{key}.png")

    bpy.ops.object.camera_add(location=center + Vector((0, -size * 3.0, size * .05)))
    camera = bpy.context.object
    camera.data.lens = 60
    aim(camera, center)
    scene.camera = camera
    for offset, energy, light_size in [((size, -size, size * 1.5), 900, size), ((-size, -size * .5, size * .4), 550, size)]:
        bpy.ops.object.light_add(type='AREA', location=center + Vector(offset))
        light = bpy.context.object
        light.data.energy = energy
        light.data.shape = 'DISK'
        light.data.size = light_size
        aim(light, center)
    bpy.ops.render.render(write_still=True)
