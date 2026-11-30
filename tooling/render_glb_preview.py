import bpy
import sys
from mathutils import Vector


def point_at(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()


args = sys.argv[sys.argv.index('--') + 1:]
model_path, output_path = args
bpy.ops.import_scene.gltf(filepath=model_path)

corners = [
    obj.matrix_world @ Vector(corner)
    for obj in bpy.context.scene.objects
    if obj.type == 'MESH'
    for corner in obj.bound_box
]
minimum = Vector((min(point.x for point in corners), min(point.y for point in corners), min(point.z for point in corners)))
maximum = Vector((max(point.x for point in corners), max(point.y for point in corners), max(point.z for point in corners)))
center = (minimum + maximum) / 2
size = max(maximum.x - minimum.x, maximum.y - minimum.y, maximum.z - minimum.z)
print(f'Model bounds: {minimum} / {maximum}')

scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x = 700
scene.render.resolution_y = 840
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = output_path
scene.world.color = (0.9, 0.9, 0.9)

bpy.ops.object.camera_add(location=center + Vector((0, -size * 2.7, 0)))
camera = bpy.context.object
point_at(camera, center)
camera.data.lens = 52
scene.camera = camera

for offset, energy, light_size in [((size, -size, size * 1.4), 1100, size), ((-size, -size, size * .6), 700, size * .8)]:
    location = center + Vector(offset)
    bpy.ops.object.light_add(type='AREA', location=location)
    light = bpy.context.object
    light.data.energy = energy
    light.data.shape = 'DISK'
    light.data.size = light_size
    point_at(light, center)

bpy.ops.render.render(write_still=True)
