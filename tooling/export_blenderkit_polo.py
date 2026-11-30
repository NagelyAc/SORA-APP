import bpy


OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_sora.glb"

# Keep only actual geometry.  BlenderKit assets can include preview planes,
# cameras or helper empties that must not reach the app viewer.
bpy.ops.object.select_all(action='DESELECT')
for obj in bpy.context.scene.objects:
    if obj.type == 'MESH':
        obj.select_set(True)

bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
print(f'Exported {OUTPUT}')
