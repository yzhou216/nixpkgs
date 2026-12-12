mkdir -p $out/lib

ln -s /usr/lib/libGL.so.1 $out/lib/
ln -s /usr/lib/libGLU.so.1 $out/lib/
ln -s /usr/lib/libGLcore.so.1 $out/lib/
ln -s /usr/lib/tls/libnvidia-tls.so.1 $out/lib/
#ln -s /usr/lib/libdrm.so.2 $out/lib/

# neededLibs is an array under structuredAttrs
libs=()
concatTo libs neededLibs

for i in "${libs[@]}"; do
    ln -s $i/lib/*.so* $out/lib/
done



