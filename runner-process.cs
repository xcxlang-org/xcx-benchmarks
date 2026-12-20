using System;
using System.Diagnostics;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Threading;

public sealed class XcxBenchJob : IDisposable {
    [StructLayout(LayoutKind.Sequential)] struct Basic {
        public long ProcessTime, JobTime; public uint Flags;
        public UIntPtr MinWorking, MaxWorking; public uint ActiveLimit;
        public UIntPtr Affinity; public uint Priority, Scheduling;
    }
    [StructLayout(LayoutKind.Sequential)] struct IO {
        public ulong ReadOps, WriteOps, OtherOps, ReadBytes, WriteBytes, OtherBytes;
    }
    [StructLayout(LayoutKind.Sequential)] struct Extended {
        public Basic Basic; public IO IO;
        public UIntPtr ProcessMemory, JobMemory, PeakProcessMemory, PeakJobMemory;
    }
    [StructLayout(LayoutKind.Sequential)] struct Accounting {
        public long User, Kernel, PeriodUser, PeriodKernel;
        public uint Faults, Total, Active, Terminated;
    }
    [DllImport("kernel32.dll", SetLastError=true, CharSet=CharSet.Unicode)]
    static extern IntPtr CreateJobObject(IntPtr attributes, string name);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool SetInformationJobObject(IntPtr job, int type, ref Extended data, uint length);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool QueryInformationJobObject(IntPtr job, int type, out Accounting data, uint length, IntPtr returned);
    [DllImport("kernel32.dll", SetLastError=true)]
    static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
    [DllImport("kernel32.dll")] static extern bool TerminateJobObject(IntPtr job, uint code);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    IntPtr job;
    public Process Process { get; private set; }

    public XcxBenchJob(ProcessStartInfo info) {
        job = CreateJobObject(IntPtr.Zero, null);
        if (job == IntPtr.Zero) throw new Win32Exception();
        try {
            Extended limits = new Extended();
            limits.Basic.Flags = 0x2000; // JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
            if (!SetInformationJobObject(job, 9, ref limits, (uint)Marshal.SizeOf(limits)))
                throw new Win32Exception();
            Process = new Process();
            Process.StartInfo = info;
            Process.Start();
            if (!AssignProcessToJobObject(job, Process.Handle) && !Process.HasExited) {
                Process.Kill();
                throw new Win32Exception();
            }
        } catch { Dispose(); throw; }
    }

    public void Stop() {
        if (job == IntPtr.Zero) return;
        TerminateJobObject(job, 1);
        Stopwatch timer = Stopwatch.StartNew();
        while (timer.ElapsedMilliseconds < 5000) {
            Accounting data;
            if (!QueryInformationJobObject(job, 1, out data,
                (uint)Marshal.SizeOf(typeof(Accounting)), IntPtr.Zero) || data.Active == 0) break;
            Thread.Sleep(10);
        }
    }

    public void Dispose() {
        if (job != IntPtr.Zero) {
            Stop();
            CloseHandle(job);
            job = IntPtr.Zero;
        }
        if (Process != null) {
            Process.Dispose();
            Process = null;
        }
    }
}
