#if os(macOS)
import Darwin
import Foundation
import RamMuskCore

/// `(free + inactive pages) × page size` via `host_statistics64`. Total is physical memory.
enum MemoryReader {
    static func read() -> MemorySnapshot? {
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }

        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride
        )

        let result = withUnsafeMutablePointer(to: &stats) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                host_statistics64(host, HOST_VM_INFO64, rebound, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }

        let pageSize = pageSizeBytes(host: host)
        guard pageSize > 0 else { return nil }

        let unusedPages = UInt64(stats.free_count) + UInt64(stats.inactive_count)
        let total = ProcessInfo.processInfo.physicalMemory
        guard total > 0 else { return nil }
        return MemorySnapshot(totalBytes: total, unusedBytes: unusedPages * pageSize)
    }

    /// `host_page_size` is the page size this host is actually using.
    /// `vm_kernel_page_size` covers the rare case where that call fails.
    private static func pageSizeBytes(host: host_t) -> UInt64 {
        var size = vm_size_t(0)
        if host_page_size(host, &size) == KERN_SUCCESS, size > 0 {
            return UInt64(size)
        }
        let kernelPage = vm_kernel_page_size
        return kernelPage > 0 ? UInt64(kernelPage) : 0
    }
}
#endif
