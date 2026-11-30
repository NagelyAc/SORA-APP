import './assets/packages/model_viewer_plus/assets/model-viewer.min.js';

(() => {
  const parseColor = (hex) => {
    const value = parseInt(String(hex || '#ffffff').replace('#', ''), 16);
    return [(value >> 16 & 255) / 255, (value >> 8 & 255) / 255, (value & 255) / 255, 1];
  };

  const darker = (hex, amount = 0.42) => {
    const c = parseColor(hex);
    return [c[0] * amount, c[1] * amount, c[2] * amount, 1];
  };

  // A small PBR profile makes the same GLB read as the selected textile instead
  // of looking like coloured plastic.  Geometry (stitching, buttons, seams) is
  // intentionally kept from the original garment mesh.
  const fabricProfile = (fabric) => ({
    taslan:    { roughness: 0.32, metallic: 0.00 },
    polar:     { roughness: 0.88, metallic: 0.00 },
    algodon:   { roughness: 0.72, metallic: 0.00 },
    lino:      { roughness: 0.79, metallic: 0.00 },
    denim:     { roughness: 0.67, metallic: 0.00 },
    gabardina: { roughness: 0.58, metallic: 0.00 },
  }[fabric] || { roughness: 0.68, metallic: 0.00 });

  const applyColors = (viewer) => {
    if (!viewer?.model?.materials) return;
    let colors = {};
    try { colors = JSON.parse(viewer.dataset.soraColors || '{}'); } catch (_) {}
    const fabric = fabricProfile(viewer.dataset.soraFabric);
    const main = parseColor(colors.main);
    const accent = parseColor(colors.accent);
    const sleeves = parseColor(colors.sleeves);
    const collar = parseColor(colors.collar);

    for (const material of viewer.model.materials) {
      const name = String(material.name || '').toLowerCase();
      const pbr = material.pbrMetallicRoughness;
      if (!pbr) continue;

      if (/button|zip|pull|brass|copper|aglet|eyelet/.test(name)) {
        pbr.setMetallicFactor?.(0.72);
        pbr.setRoughnessFactor?.(0.25);
        continue;
      }
      if (/stitch|thread/.test(name)) {
        pbr.setBaseColorFactor(accent);
        pbr.setRoughnessFactor?.(0.63);
      } else if (/rib|collar|cuff|trim/.test(name)) {
        pbr.setBaseColorFactor(collar);
        pbr.setRoughnessFactor?.(Math.min(0.92, fabric.roughness + 0.12));
      } else if (/sleeve/.test(name)) {
        pbr.setBaseColorFactor(sleeves);
        pbr.setRoughnessFactor?.(fabric.roughness);
      } else if (/_in|lining/.test(name)) {
        pbr.setBaseColorFactor(darker(colors.main));
        pbr.setRoughnessFactor?.(0.84);
      } else {
        pbr.setBaseColorFactor(main);
        pbr.setRoughnessFactor?.(fabric.roughness);
      }
      pbr.setMetallicFactor?.(fabric.metallic);
    }
  };

  window.soraUpdateGarmentView = (containerId, src, main, accent, sleeves, collar, fabric) => {
    const colors = {main, accent, sleeves, collar};
    const root = document.getElementById(containerId);
    if (!root) return;

    root.querySelectorAll('model-viewer').forEach((viewer) => {
      viewer.dataset.soraColors = JSON.stringify(colors || {});
      viewer.dataset.soraFabric = fabric || 'algodon';
      if (!viewer.dataset.soraListener) {
        viewer.addEventListener('load', () => applyColors(viewer));
        viewer.dataset.soraListener = 'ready';
      }
      if (viewer.getAttribute('src') !== src) viewer.setAttribute('src', src);
      applyColors(viewer);
    });
  };
})();




