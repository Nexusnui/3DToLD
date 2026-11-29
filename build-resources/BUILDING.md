This is intended for documenting on how setup the development environment and build the distributable files for this project.

## Setup Project Development Environment
(The instructions for setting up the project are currently work in progress and have not been verified to work)
1. Get the project code  
    Navigate to the directory for your project and use git to clone the repository(better a fork your created). Change the branch if necessary.
2. Setup virtual environment  
    Go the project folder and create are virtual environment for python and activate it.
3. Install the project  
    In the project folder and with the virtual environment activated run:  
    `pip install -e .`  
    This install the project as an editable package.
4. Install build requirements(optional)  
    In the project folder and with the virtual environment activated run:  
    `pip install --group build-dependencies`  
    This installs the build requirements, these are only required if you want to build the python package or binaries(the Windows exe for example).
5. Run the app  
    You should now be able to run the app with `python ./ThreeDToLD/app.py` or `python -m ThreeDToLD`
    (With the virtual environment activated)


## Build Python Packages

To build the python package open a terminal in the project folder with virtual environment activated and run
`python -m build`. 
This creates both a ".tar.gz" and ".whl" file in the "dist" folder, either can be installed with pip/pipx.

## Build the Windows Executables

To build the Windows executable open a terminal in the project folder with virtual environment activated and run 
`pyinstaller app_windows.spec --noconfirm` to build the executable for the installer and
`pyinstaller app_windows_portable.spec` for the portable version. The result is placed in the "dist" folder.

## Creating the Windows Installer

After building the executables the installer is created by compiling "InnoSetupScript.iss" with InnoSetup.
