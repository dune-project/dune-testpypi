# setup an external venv
python3 -m venv dune-env
. dune-env/bin/activate
pip install matplotlib mpi4py

# ../repos contains the core dune and dune-fem repositories
# both checkedout and packaged.
# Here we are using the source versions so we build the dune-grid
# toolchain first but install the other packages into the venv using the
# setup.py/pyrpoject.toml located in dune-grid
pushd ../repos
cd dune-grid
pip install .
dunecontrol --current all

# show what has been installed - dune-grid should show up here as # 'editable'
pip list | grep dune

# try out one of the tests
cd build-cmake
make test-yaspgrid-yaspfactory-2d
ctest -R test-yaspgrid-yaspfactory-2d

popd

# now test the python side
python -m dune.grid
cd grid_tutorial
python -u example.py
cd ..
