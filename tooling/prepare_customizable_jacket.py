import bpy


SOURCE = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\casaca_sora.glb"
OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\casaca_sora.glb"


def neutralize(material, name):
    material.name = name
    material.use_nodes = True
    bsdf = next((node for node in material.node_tree.nodes if node.type == 'BSDF_PRINCIPLED'), None)
    if not bsdf:
        return
    socket = bsdf.inputs.get('Base Color')
    for link in list(socket.links):
        material.node_tree.links.remove(link)
    socket.default_value = (1, 1, 1, 1)


bpy.ops.import_scene.gltf(filepath=SOURCE)
jacket = next((obj for obj in bpy.context.scene.objects if obj.type == 'MESH' and obj.name != 'Cube'), None)
if jacket is None:
    raise RuntimeError('No se encontró la malla de la casaca')

# Material roles identified from this asset: MAIN TOP is the torso, HAND is
# the sleeves, and RIBBONS contains collar/cuffs/ribbing.
for material in jacket.data.materials:
    if material is None:
        continue
    name = material.name.upper()
    if 'MAIN' in name or 'TOP' in name:
        neutralize(material, 'body')
    elif 'HAND' in name or 'SLEEVE' in name:
        neutralize(material, 'sleeves')
    else:
        neutralize(material, 'trim')

bpy.ops.object.select_all(action='DESELECT')
jacket.select_set(True)
bpy.context.view_layer.objects.active = jacket
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
print(f'Prepared customizable jacket: {OUTPUT}')
