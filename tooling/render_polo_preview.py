import bpy
from mathutils import Vector

print('Starting SORA polo preview render')


def point_at(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()


scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x = 700
scene.render.resolution_y = 840
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = r"C:\Users\LENOVO\Documents\Soraapp\tooling\polo_preview.png"
scene.world.color = (0.055, 0.065, 0.075)

bpy.ops.object.camera_add(location=(0, -11.5, 0.0))
camera = bpy.context.object
point_at(camera, (0, 0, 0.0))
camera.data.lens = 56
scene.camera = camera

for location, energy, size in [((4, -5, 6), 1050, 5), ((-4, -3, 2), 600, 4), ((0, 2, 4), 500, 3)]:
    bpy.ops.object.light_add(type='AREA', location=location)
    light = bpy.context.object
    light.data.energy = energy
    light.data.shape = 'DISK'
    light.data.size = size
    point_at(light, (0, 0, 0))

bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, -2.18))
floor = bpy.context.object
floor.data.materials.append(bpy.data.materials.new('Studio floor'))
floor.data.materials[0].diffuse_color = (0.11, 0.13, 0.15, 1)

bpy.ops.wm.save_as_mainfile(filepath=r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_realista.blend")
bpy.ops.render.render(write_still=True)
print('Finished SORA polo preview render')
