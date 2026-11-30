import bpy
import sys


path = sys.argv[sys.argv.index('--') + 1]
bpy.ops.import_scene.gltf(filepath=path)
for obj in bpy.context.scene.objects:
    if obj.type == 'MESH':
        print('OBJECT:', obj.name)
        for index, material in enumerate(obj.data.materials):
            print(f'  SLOT {index}: {material.name if material else "None"}')
