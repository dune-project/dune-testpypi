# setup an external venv
python3 -m venv dune-env
. dune-env/bin/activate
pip install matplotlib mpi4py

# ../repos contains the core dune and dune-fem repositories
# both checkedout and packaged.
# Here we are using the source versions so we build the dune-grid
# toolchain first:
pushd ../repos
cd dune-grid
pip install .
dunecontrol --current all

pip list | grep dune

cd build-cmake
make build-tests
make tests
popd

python -m dune.grid
cd grid_tutorial
python -u example.py
cd ..
