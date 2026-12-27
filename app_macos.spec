# -*- mode: python ; coding: utf-8 -*-
from PyInstaller.utils.hooks import collect_data_files


datas = [
    ('ThreeDToLD/icons/3DToLD_icon.ico', 'ThreeDToLD/icons'),
    ('ThreeDToLD/icons/reload-icon.svg', 'ThreeDToLD/icons'),
    ('ThreeDToLD/icons/Loading_Animation.webm', 'ThreeDToLD/icons'),
    ('ThreeDToLD/icons/Loading_Symbol.png', 'ThreeDToLD/icons'),
    ('ThreeDToLD/brick_data/*_brick_resources.toml',
     'ThreeDToLD/brick_data'),
    ('LICENSE', '.'),
    ('ThreeDToLD/ui_elements/viewer_template.html',
     'ThreeDToLD/ui_elements'),
    ('ThreeDToLD/ui_elements/js-libraries',
     'ThreeDToLD/ui_elements/js-libraries'),
    ('ThreeDToLD/ui_elements/environment',
     'ThreeDToLD/ui_elements/environment'),
    ('ThreeDToLD/default_config.toml', 'ThreeDToLD'),
    ('build-resources/macos/install_info', 'ThreeDToLD'),
]

datas += collect_data_files('collada')
datas += collect_data_files('trimesh')
datas += collect_data_files('lxml')

a = Analysis(
    ['ThreeDToLD/app.py'],
    pathex=[],
    binaries=[],
    datas=datas,
    hiddenimports=[
        'cascadio',
        'manifold3d',
        'networkx',
        'PIL',
        'collada',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=['pkg_resources'],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='3DToLD',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name='3DToLD',
)
app = BUNDLE(
    coll,
    name='3DToLD.app',
    icon='ThreeDToLD/icons/3DToLD_icon.icns',
    bundle_identifier='de.nexusnui.3dtold',
)
