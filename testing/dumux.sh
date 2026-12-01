# this tests dumux as external package which provides
# a Python package outside the dune namespace

dumux_url="https://github.com/dumux/dumux.git"

# source the clonemodule function and make the core module visible
. ../package
python3 -m venv dune-env
. dune-env/bin/activate
pip install requests
if [ "$RUNNER_OS" == "macOS" ]; then
    # macos mpi4py wheels fail to detect correct mpi compiler so need
    # compilation from source
    MPICC="$(brew --prefix open-mpi)/bin/mpicc" \
      pip install --no-binary=mpi4py mpi4py
else
    pip install mpi4py
fi
pip install --find-links file://$PWD/../dist dune.common dune.grid dune.geometry dune.localfunctions dune.istl

# clone dumux
echo "cloning dumux master"
clonemodule dumux "$dumux_url" master master
echo "done"

# configure
dunecontrol --opts=dumux/cmake.opts --only=dumux all

pushd dumux/test/python
python test_gridgeometry.py
python test_1p.py
popd
