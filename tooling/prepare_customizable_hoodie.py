import bpy


SOURCE = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polera_sora.glb"
OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polera_customizable.glb"


def neutralize(material, name):
    material.name = name
    material.use_nodes = True
    bsdf = next((node for node in material.node_tree.nodes if node.type == 'BSDF_PRINCIPLED'), None)
    if bsdf is None:
        return
    socket = bsdf.inputs.get('Base Color')
    for link in list(socket.links):
        material.node_tree.links.remove(link)
    socket.default_value = (1, 1, 1, 1)


bpy.ops.import_scene.gltf(filepath=SOURCE)
hoodie = next((obj for obj in bpy.context.scene.objects if obj.type == 'MESH' and obj.name != 'Cube'), None)
if hoodie is None:
    raise RuntimeError('No se encontró la malla de la polera')

for material in hoodie.data.materials:
    if material is None:
        continue
    source_name = material.name.lower()
    if 'brazo' in source_name or 'sleeve' in source_name:
        neutralize(material, 'sleeves')
    elif 'capucha' in source_name or 'hood' in source_name:
        neutralize(material, 'collar')
    elif 'pretina' in source_name or 'rib' in source_name or 'cuff' in source_name:
        neutralize(material, 'trim')
    else:
        neutralize(material, 'body')

bpy.ops.object.select_all(action='DESELECT')
hoodie.select_set(True)
bpy.context.view_layer.objects.active = hoodie
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
