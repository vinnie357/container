//===----------------------------------------------------------------------===//
// Copyright © 2026 Apple Inc. and the container project authors.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//   https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//===----------------------------------------------------------------------===//

import ContainerPersistence
import Foundation
import Testing

@testable import ContainerCluster

@Suite("Cluster kernel selection")
struct ClusterKernelSelectionTests {
    @Test func defaultsToInstalledKernel() throws {
        let command = try ClusterCreate.parse([])
        #expect(command.kernel == nil)
        let nodes = try command.makeNodeProvisioners(containerSystemConfig: .init(), fqdn: nil)
        #expect(nodes.controlPlane.managementFlags(publishPorts: [], volumes: []).kernel == nil)
    }

    @Test func preservesAbsolutePath() throws {
        let path = FileManager.default.temporaryDirectory.appendingPathComponent("selected-kernel").path
        #expect(try ClusterCreate.parse(["--kernel", path]).kernel == path)
    }

    @Test func resolvesRelativePathLikeContainerRun() throws {
        let path = "kernels/selected-kernel"
        let expected = URL(fileURLWithPath: path, relativeTo: .currentDirectory()).absoluteURL.path(percentEncoded: false)
        #expect(try ClusterCreate.parse(["--kernel", path]).kernel == expected)
    }

    @Test func forwardsKernelToControlPlaneAndEveryWorker() throws {
        let command = try ClusterCreate.parse(["--kernel", "kernels/selected-kernel", "--workers", "2"])
        let nodes = try command.makeNodeProvisioners(containerSystemConfig: .init(), fqdn: nil)
        #expect(nodes.workers.count == 2)
        for node in [nodes.controlPlane] + nodes.workers {
            #expect(node.managementFlags(publishPorts: [], volumes: []).kernel == command.kernel)
        }
    }

    @Test func workersAlsoDefaultToInstalledKernel() throws {
        let command = try ClusterCreate.parse(["--workers", "1"])
        let nodes = try command.makeNodeProvisioners(containerSystemConfig: .init(), fqdn: nil)
        #expect(nodes.workers.count == 1)
        let worker = try #require(nodes.workers.first)
        #expect(worker.managementFlags(publishPorts: [], volumes: []).kernel == nil)
    }
}
