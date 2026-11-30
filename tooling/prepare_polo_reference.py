import bpy
import math


IMAGE = r"C:\Users\LENOVO\Documents\Soraapp\assets\references\polo_multivista_referencia.png"
OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_referencia.blend"

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

image = bpy.data.images.load(IMAGE, check_existing=True)
bpy.ops.object.empty_add(type='IMAGE', location=(0, 0, 0), rotation=(math.pi / 2, 0, 0))
reference = bpy.context.object
reference.name = 'Referencia polo - frente, costado y espalda'
reference.data = image
reference.empty_display_size = 8
reference.empty_image_depth = 'BACK'
reference.color[3] = .86

# Scene is in centimetre-friendly units for tracing garment proportions.
bpy.context.scene.unit_settings.system = 'METRIC'
bpy.context.scene.unit_settings.length_unit = 'CENTIMETERS'
bpy.context.scene.render.resolution_x = 1400
bpy.context.scene.render.resolution_y = 900

bpy.ops.wm.save_as_mainfile(filepath=OUTPUT)
print(f'Reference saved in {OUTPUT}')
