import bpy


OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_sora.glb"


def clone_fabric(source, name):
    material = source.copy()
    material.name = name
    material.use_nodes = True
    nodes = material.node_tree.nodes
    bsdf = next((node for node in nodes if node.type == 'BSDF_PRINCIPLED'), None)
    if bsdf:
        # Let SORA supply the visible colour.  Roughness/normal texture links
        # stay untouched, so fabric weave and folds remain realistic.
        base_color = bsdf.inputs.get('Base Color')
        if base_color:
            for link in list(base_color.links):
                material.node_tree.links.remove(link)
            base_color.default_value = (1, 1, 1, 1)
    return material


shirt = bpy.data.objects.get('Polo Shirt.001')
if shirt is None or shirt.type != 'MESH':
    raise RuntimeError('No se encontró la malla Polo Shirt.001')

original_fabric = shirt.data.materials[0]
original_buttons = shirt.data.materials[1]
button_faces = {polygon.index for polygon in shirt.data.polygons if polygon.material_index == 1}
body = clone_fabric(original_fabric, 'body')
sleeves = clone_fabric(original_fabric, 'sleeves')
collar = clone_fabric(original_fabric, 'collar')
buttons = original_buttons.copy()
buttons.name = 'buttons'

shirt.data.materials.clear()
shirt.data.materials.append(body)
shirt.data.materials.append(sleeves)
shirt.data.materials.append(collar)
shirt.data.materials.append(buttons)

# The downloaded polo is a single mesh.  Assign fabric zones by their real
# positions: the arms are the outer lateral fabric and the collar is the top
# collar band.  Buttons preserve their original material.
for polygon in shirt.data.polygons:
    center = polygon.center
    if polygon.index in button_faces:
        polygon.material_index = 3
    elif center.z > 0.585:
        polygon.material_index = 2
    elif abs(center.x) > 0.225 and center.z > 0.16:
        polygon.material_index = 1
    else:
        polygon.material_index = 0

# Export only the shirt: the BlenderKit preview plane is named Cube and must
# never be sent to the application.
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
print(f'Exported customizable polo: {OUTPUT}')
