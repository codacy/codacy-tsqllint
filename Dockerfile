FROM mcr.microsoft.com/dotnet/sdk:8.0 AS buildimage

WORKDIR /workdir/

COPY . .
RUN dotnet publish -c Release

FROM mcr.microsoft.com/dotnet/runtime:8.0

COPY --from=buildimage /workdir/src/Analyzer/bin/Release/netcoreapp8.0/publish/*.dll \
                       /workdir/src/Analyzer/bin/Release/netcoreapp8.0/publish/Analyzer.runtimeconfig.json /opt/docker/bin/

COPY docs /docs/

RUN adduser --uid 2004 --disabled-password --gecos "" docker
RUN chown -R docker:docker /docs

# Don't take advisory locks on the files .NET opens. The source is mounted read-only over NFS, where a lock
# request can wait for the NFS server's grace period after it starts.
ENV DOTNET_SYSTEM_IO_DISABLEFILELOCKING=1

ENTRYPOINT [ "dotnet", "/opt/docker/bin/Analyzer.dll" ]
