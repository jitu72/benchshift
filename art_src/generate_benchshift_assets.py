"""Generate original procedural Benchshift hardware assets.

Run with:
  blender --background --python art_src/generate_benchshift_assets.py -- game/assets/parts
"""

import os
import sys

import bpy
from mathutils import Vector


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def material(name, color, metallic=0.0, roughness=0.5):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    return mat


def box(name, location, scale, mat, bevel=0.03):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        modifier = obj.modifiers.new("Edge bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 2
        obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
    obj.data.materials.append(mat)
    return obj


def cylinder(name, location, radius, depth, mat, vertices=32):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    return obj


def export_asset(output_dir, name):
    bpy.ops.object.select_all(action="SELECT")
    path = os.path.join(output_dir, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)


def generate_case(output_dir):
    clear_scene()
    graphite = material("Benchshift graphite", (0.035, 0.055, 0.070), 0.15, 0.48)
    steel = material("Benchshift steel", (0.18, 0.21, 0.23), 0.78, 0.35)
    shroud = material("Benchshift shroud", (0.025, 0.032, 0.035), 0.10, 0.55)
    box("case_shell", (0, 0, 0), (0.31, 0.48, 0.34), graphite, 0.012)
    box("left_rail", (-0.155, 0, 0), (0.012, 0.47, 0.34), steel, 0.004)
    box("right_rail", (0.155, 0, 0), (0.012, 0.47, 0.34), steel, 0.004)
    box("psu_shroud", (0, -0.155, 0.02), (0.30, 0.13, 0.30), shroud, 0.008)
    export_asset(output_dir, "dock32")


def generate_ram(output_dir):
    clear_scene()
    pcb = material("Benchshift teal PCB", (0.025, 0.20, 0.20), 0.05, 0.42)
    spreader = material("Benchshift nickel spreader", (0.18, 0.24, 0.26), 0.82, 0.28)
    gold = material("Benchshift gold contacts", (0.55, 0.32, 0.08), 0.82, 0.25)
    box("ram_pcb", (0, 0, 0), (0.133, 0.006, 0.031), pcb, 0.002)
    box("ram_spreader", (0, 0.006, 0), (0.130, 0.009, 0.028), spreader, 0.006)
    box("ram_contacts", (0, -0.008, -0.015), (0.118, 0.002, 0.004), gold, 0.001)
    export_asset(output_dir, "reed8")


def generate_gpu(output_dir):
    clear_scene()
    graphite = material("Benchshift GPU graphite", (0.07, 0.09, 0.10), 0.32, 0.38)
    black = material("Benchshift fan frame", (0.018, 0.022, 0.024), 0.10, 0.55)
    metal = material("Benchshift GPU bracket", (0.30, 0.32, 0.33), 0.86, 0.25)
    box("gpu_shroud", (0, 0, 0), (0.28, 0.055, 0.115), graphite, 0.012)
    box("gpu_bracket", (-0.142, 0, 0), (0.008, 0.055, 0.115), metal, 0.002)
    for x in (-0.070, 0.070):
        cylinder("gpu_fan", (x, 0.031, 0), 0.043, 0.008, black, 24)
    export_asset(output_dir, "arclet_s")


def generate_cooler(output_dir):
    clear_scene()
    aluminum = material("Benchshift brushed aluminum", (0.43, 0.46, 0.46), 0.92, 0.30)
    black = material("Benchshift cooler fan", (0.025, 0.030, 0.032), 0.10, 0.52)
    box("cooler_core", (0, 0, 0), (0.085, 0.150, 0.032), aluminum, 0.004)
    for z in [-0.060, -0.030, 0.0, 0.030, 0.060]:
        box("cooler_fin", (0, z * 0.0, z), (0.090, 0.150, 0.004), aluminum, 0.001)
    cylinder("cooler_fan", (0, 0.085, 0), 0.050, 0.012, black, 28)
    export_asset(output_dir, "tower_cooler")


def main():
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1:]
    output_dir = argv[0] if argv else "game/assets/parts"
    os.makedirs(output_dir, exist_ok=True)
    generate_case(output_dir)
    generate_ram(output_dir)
    generate_gpu(output_dir)
    generate_cooler(output_dir)
    print("Generated Benchshift procedural GLB assets in", output_dir)


main()
