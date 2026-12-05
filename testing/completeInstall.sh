python3 -m venv dune-env
. dune-env/bin/activate
pip install matplotlib scikit-build
if [ "$RUNNER_OS" == "macOS" ]; then
    # macos mpi4py wheels fail to detect correct mpi compiler so need
    # compilation from source
    MPICC="$(brew --prefix open-mpi)/bin/mpicc" \
      pip install --no-binary=mpi4py mpi4py
else
    pip install mpi4py
fi


pip install --find-links file://$PWD/../dist dune.grid
python -m dune.grid
cd grid_tutorial
python example.py
cd ..

pip install --find-links file://$PWD/../dist dune.vem
python -m dune.fem tutorial
cd fem_tutorial
python laplace-adaptive.py
python vemdemo.py
cd ..
