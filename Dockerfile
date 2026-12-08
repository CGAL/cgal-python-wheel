FROM quay.io/pypa/manylinux_2_28_x86_64:latest

RUN dnf -y install epel-release && dnf config-manager --set-enabled powertools && \
    dnf -y install \
    curl \
    eigen3-devel \
    metis-devel \
    gmp-devel \
    mpfr-devel \
    tar \
    unzip \
    python3-devel \
    swig \
    zlib-devel && dnf clean all

# CGAL requires oneTBB (oneapi::tbb)
RUN curl -s -SL "https://github.com/uxlfoundation/oneTBB/releases/download/v2022.2.0/oneapi-tbb-2022.2.0-lin.tgz" | tar xz -C /tmp && \
    cp -r /tmp/oneapi-tbb-2022.2.0/include/* /usr/include/ && \
    cp -P /tmp/oneapi-tbb-2022.2.0/lib/intel64/gcc4.8/* /usr/lib64/ && \
    rm -rf /tmp/oneapi-tbb-2022.2.0

RUN cd /tmp && curl -s -SL "https://github.com/CGAL/LAStools/archive/master.zip" -o laslib.zip && unzip laslib.zip && \
    cd LAStools-master && \
    mkdir build && cd build && \
    cmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .. && make -j 6 && make install && cd / && rm -rf /tmp/LAStools-master

RUN curl -s -SL "https://archives.boost.io/release/1.84.0/source/boost_1_84_0.tar.gz" | tar xz -C /tmp && \
    cd /tmp/boost_1_84_0 && \
    ./bootstrap.sh --prefix=/usr/local --with-libraries=system,filesystem,program_options,iostreams,serialization && \
    ./b2 -j 6 install && cd / && rm -rf /tmp/boost_1_84_0

RUN pip3 install wheel auditwheel

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
