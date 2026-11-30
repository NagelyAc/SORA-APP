import bpy


SOURCE = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_manual.glb"
OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_sora.glb"


def neutralize_base_color(material, name):
    material.name = name
    material.use_nodes = True
    bsdf = next((node for node in material.node_tree.nodes if node.type == 'BSDF_PRINCIPLED'), None)
    if bsdf:
        input_socket = bsdf.inputs.get('Base Color')
        for link in list(input_socket.links):
            material.node_tree.links.remove(link)
        input_socket.default_value = (1, 1, 1, 1)


bpy.ops.import_scene.gltf(filepath=SOURCE)
shirt = bpy.data.objects.get('Polo Shirt.001')
if shirt is None:
    raise RuntimeError('No se encontró la malla del polo manual')

for material in shirt.data.materials:
    if material is None:
        continue
    lower = material.name.lower()
    if lower == 'polo shirt':
        neutralize_base_color(material, 'body')
    elif lower in ('sleeves', 'collar'):
        neutralize_base_color(material, lower)
    elif 'button' in lower:
        material.name = 'buttons'

bpy.ops.object.select_all(action='DESELECT')
shirt.select_set(True)
bpy.context.view_layer.objects.active = shirt
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
print(f'Finalized manual polo: {OUTPUT}')
