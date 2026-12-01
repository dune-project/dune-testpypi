echo "$0 currently disabled due to package version collision."
exit 0

# do not run on macOS, currently failing because of CGAL
if [ "$3" = "macOS" ]; then
  echo "$0 disabled on Mac OS"
  exit 0
fi


#base="https://gitlab.dune-project.org"
base=$4
coreurl="$base"
femurl="$base"
exturl="$base"

if [ "$base" = "https://gitlab.dune-project.org" ]; then
  coreurl="$base/core"
  femurl="$base/dune-fem"
  exturl="$base/extensions"
fi

python3 -m venv dune-env
. dune-env/bin/activate
pip install scikit-build requests
if [ "$RUNNER_OS" == "macOS" ]; then
    # macos mpi4py wheels fail to detect correct mpi compiler so need
    # compilation from source
    MPICC="$(brew --prefix open-mpi)/bin/mpicc" \
      pip install --no-binary=mpi4py mpi4py
else
    pip install mpi4py
fi
pip install --find-links file://$PWD/../dist dune.fem

# install dune-mmesh
. ../package

echo "cloning dune-mmesh with branch $1"
clonemodule dune-mmesh "$base/extensions/dune-mmesh.git" $1 $1
echo "done"

cd dune-mmesh
echo $PWD
package $PWD/../..
echo "PACKAGED"
cd ..
pip install --find-links file://$PWD/dune-mmesh/dist --find-links file://$PWD/../dist dune.mmesh
pip list

# Workaround: install dune-fem again to fix version mixmatch
pip install --force-reinstall --find-links file://$PWD/../dist dune.fem

# test that it can be used within dune-fem
cd dune-mmesh/scripts
python test.py
