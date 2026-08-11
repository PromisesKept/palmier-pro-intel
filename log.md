-------------------------------------
Translated Report (Full Report Below)
-------------------------------------

Process:               PalmierPro [1785]
Path:                  /Applications/PalmierPro-Intel.app/Contents/MacOS/PalmierPro
Identifier:            io.palmier.pro
Version:               0.6.15 (76)
Code Type:             X86-64 (Native)
Parent Process:        launchd [1]
User ID:               501

Date/Time:             2026-08-11 15:41:54.0472 +0300
OS Version:            macOS 15.7.7 (24G720)
Report Version:        12
Anonymous UUID:        F7EBC8CF-0A4A-F378-A1F3-97ED47AB1C71


Time Awake Since Boot: 25000 seconds

System Integrity Protection: disabled

Crashed Thread:        0  Dispatch queue: com.apple.main-thread

Exception Type:        EXC_BAD_ACCESS (SIGSEGV)
Exception Codes:       KERN_INVALID_ADDRESS at 0x000007fc860c5b50
Exception Codes:       0x0000000000000001, 0x000007fc860c5b50

VM Region Info: 0x7fc860c5b50 is not in any region.  Bytes after previous region: 8774670244689  Bytes before following region: 96771954156720
      REGION TYPE                    START - END         [ VSIZE] PRT/MAX SHRMOD  REGION DETAIL
      mapped file                 182f0c000-182f20000    [   80K] rw-/rwx SM=S/A  Object_id=c9b0343f
--->  GAP OF 0x5ffe7d0e0000 BYTES
      MALLOC_NANO              600000000000-600020000000 [512.0M] rw-/rwx SM=PRV  

Thread 0 Crashed::  Dispatch queue: com.apple.main-thread
0   libobjc.A.dylib               	    0x7ff817cbe48b lookUpImpOrForward + 49
1   libobjc.A.dylib               	    0x7ff817cbdc5b _objc_msgSend_uncached + 75
2   Foundation                    	    0x7ff819394064 -[_NSUndoStack popAndInvoke] + 192
3   Foundation                    	    0x7ff819393dc2 -[NSUndoManager undoNestedGroup] + 343
4   AppKit                        	    0x7ff81bdd8aa6 -[NSApplication(NSResponder) sendAction:to:from:] + 444
5   AppKit                        	    0x7ff81bec337f -[NSMenuItem _corePerformAction] + 455
6   AppKit                        	    0x7ff81c6b39b9 _NSMenuPerformActionWithHighlighting + 185
7   AppKit                        	    0x7ff81c4c4259 -[NSMenu _performKeyEquivalentForItemAtIndex:] + 90
8   AppKit                        	    0x7ff81bec2063 -[NSMenu performKeyEquivalent:] + 411
9   AppKit                        	    0x7ff81c683a4c routeKeyEquivalent + 665
10  AppKit                        	    0x7ff81c680d0a -[NSApplication(NSEventRouting) sendEvent:] + 818
11  AppKit                        	    0x7ff81c1e4c27 -[NSApplication _handleEvent:] + 65
12  AppKit                        	    0x7ff81bbe5ed5 -[NSApplication run] + 654
13  PalmierPro                    	       0x103e8f213 PalmierPro_main + 451 (main.swift:18)
14  dyld                          	    0x7ff817d03530 start + 3056

Thread 1:: com.apple.NSEventThread
0   libsystem_kernel.dylib        	    0x7ff818066b4a mach_msg2_trap + 10
1   libsystem_kernel.dylib        	    0x7ff8180756bc mach_msg2_internal + 83
2   libsystem_kernel.dylib        	    0x7ff81806dbc3 mach_msg_overwrite + 574
3   libsystem_kernel.dylib        	    0x7ff818066e3b mach_msg + 19
4   CoreFoundation                	    0x7ff818192b82 __CFRunLoopServiceMachPort + 145
5   CoreFoundation                	    0x7ff8181915cf __CFRunLoopRun + 1430
6   CoreFoundation                	    0x7ff818190a02 CFRunLoopRunSpecific + 536
7   AppKit                        	    0x7ff81bd499ff _NSEventThread + 127
8   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
9   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 2:: caulk.messenger.shared:17
0   libsystem_kernel.dylib        	    0x7ff818066ac6 semaphore_wait_trap + 10
1   caulk                         	    0x7ff82379da42 caulk::semaphore::timed_wait(double) + 158
2   caulk                         	    0x7ff82379d964 caulk::concurrent::details::worker_thread::run() + 30
3   caulk                         	    0x7ff82379d6a8 void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*) + 41
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 3:: caulk.messenger.shared:high
0   libsystem_kernel.dylib        	    0x7ff818066ac6 semaphore_wait_trap + 10
1   caulk                         	    0x7ff82379da42 caulk::semaphore::timed_wait(double) + 158
2   caulk                         	    0x7ff82379d964 caulk::concurrent::details::worker_thread::run() + 30
3   caulk                         	    0x7ff82379d6a8 void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*) + 41
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 4:: com.apple.coremedia.imagequeue.coreanimation.common
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237dce9d WaitOnConditionTimed + 78
3   CoreMedia                     	    0x7ff8237c99f8 FigSemaphoreWaitRelative + 136
4   MediaToolbox                  	    0x7ff82987e1ea 0x7ff8295eb000 + 2699754
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 5:: caulk::deferred_logger
0   libsystem_kernel.dylib        	    0x7ff818066ac6 semaphore_wait_trap + 10
1   caulk                         	    0x7ff82379da42 caulk::semaphore::timed_wait(double) + 158
2   caulk                         	    0x7ff82379d964 caulk::concurrent::details::worker_thread::run() + 30
3   caulk                         	    0x7ff82379d6a8 void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*) + 41
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 6:: com.apple.NSURLConnectionLoader
0   libsystem_kernel.dylib        	    0x7ff818066b4a mach_msg2_trap + 10
1   libsystem_kernel.dylib        	    0x7ff8180756bc mach_msg2_internal + 83
2   libsystem_kernel.dylib        	    0x7ff81806dbc3 mach_msg_overwrite + 574
3   libsystem_kernel.dylib        	    0x7ff818066e3b mach_msg + 19
4   CoreFoundation                	    0x7ff818192b82 __CFRunLoopServiceMachPort + 145
5   CoreFoundation                	    0x7ff8181915cf __CFRunLoopRun + 1430
6   CoreFoundation                	    0x7ff818190a02 CFRunLoopRunSpecific + 536
7   CFNetwork                     	    0x7ff81dae37f8 +[__CFN_CoreSchedulingSetRunnable _run:] + 447
8   Foundation                    	    0x7ff8192cfd29 __NSThread__start__ + 1014
9   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
10  libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 7:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 8:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 9:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 10:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 11:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 12:: com.apple.coremedia.rootQueue.fP-45.mP-47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 13:: com.apple.coremedia.rootQueue.fP-47.mP-47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 14:: com.apple.coremedia.rootQueue.fP-47.mP-47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 15:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 16:
0   libsystem_pthread.dylib       	    0x7ff8180a4834 start_wqthread + 0

Thread 17:: com.apple.coremedia.sharedRootQueue.50
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 18:: com.apple.coremedia.sharedRootQueue.48
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 19:: com.apple.coremedia.sharedRootQueue.49
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 20:: com.apple.coremedia.sharedRootQueue.48
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 21:: com.apple.coremedia.sharedRootQueue.49
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 22:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 23:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 24:: com.apple.coremedia.sharedRootQueue.49
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 25:: com.apple.coremedia.rootQueue.fP-48.mP-47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 26:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 27:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 28:: com.apple.coremedia.rootQueue.fP-47.mP-47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 29:: com.apple.coremedia.sharedRootQueue.47
0   libsystem_kernel.dylib        	    0x7ff818066ade semaphore_timedwait_trap + 10
1   libdispatch.dylib             	    0x7ff817f2bc5b _dispatch_sema4_timedwait + 52
2   libdispatch.dylib             	    0x7ff817eff09e _dispatch_semaphore_wait_slow + 58
3   libdispatch.dylib             	    0x7ff817f0c9b8 _dispatch_worker_thread + 322
4   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
5   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 30:: com.apple.coremedia.videoprocessor
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237de06c WaitOnCondition + 11
3   CoreMedia                     	    0x7ff8237c99ff FigSemaphoreWaitRelative + 143
4   MediaToolbox                  	    0x7ff8298775fc 0x7ff8295eb000 + 2672124
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 31:: com.apple.coremedia.videomediaconverter
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237de06c WaitOnCondition + 11
3   CoreMedia                     	    0x7ff8237c99ff FigSemaphoreWaitRelative + 143
4   MediaToolbox                  	    0x7ff8298775fc 0x7ff8295eb000 + 2672124
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 32:: com.apple.coremedia.videomediaconverter
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237de06c WaitOnCondition + 11
3   CoreMedia                     	    0x7ff8237c99ff FigSemaphoreWaitRelative + 143
4   MediaToolbox                  	    0x7ff8298775fc 0x7ff8295eb000 + 2672124
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 33:: com.apple.coremedia.videomentor
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237de06c WaitOnCondition + 11
3   CoreMedia                     	    0x7ff8237c99ff FigSemaphoreWaitRelative + 143
4   MediaToolbox                  	    0x7ff829740614 0x7ff8295eb000 + 1398292
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15

Thread 34:: com.apple.coremedia.videomentor
0   libsystem_kernel.dylib        	    0x7ff8180696f6 __psynch_cvwait + 10
1   libsystem_pthread.dylib       	    0x7ff8180a92ae _pthread_cond_wait + 988
2   CoreMedia                     	    0x7ff8237de06c WaitOnCondition + 11
3   CoreMedia                     	    0x7ff8237c99ff FigSemaphoreWaitRelative + 143
4   MediaToolbox                  	    0x7ff829740614 0x7ff8295eb000 + 1398292
5   CoreMedia                     	    0x7ff8237dcb5d figThreadMain + 237
6   libsystem_pthread.dylib       	    0x7ff8180a8e05 _pthread_start + 115
7   libsystem_pthread.dylib       	    0x7ff8180a4857 thread_start + 15


Thread 0 crashed with X86 Thread State (64-bit):
  rax: 0x00007fc860cd3080  rbx: 0x0000000000000003  rcx: 0x0000000000000003  rdx: 0x000007fc860c5b30
  rdi: 0x00007fc860cd3080  rsi: 0x00007ff837705a84  rbp: 0x00007ff7be253e10  rsp: 0x00007ff7be253dc0
   r8: 0x00007fc869028038   r9: 0x00007fc860a4c920  r10: 0x000007fc860c5b30  r11: 0x00007ff837705a84
  r12: 0x000007fc860c5b30  r13: 0x00007fc860cd3080  r14: 0x00007ffffffffff8  r15: 0x0f007ffffffffff8
  rip: 0x00007ff817cbe48b  rfl: 0x0000000000000206  cr2: 0x0000000000000000
  
Logical CPU:     0
Error Code:      0x020000b8 
Trap Number:     133

Thread 0 instruction stream:
  59 66 0f 6f 5d b0 66 0f-6f 65 c0 5e 66 0f 6f 6d  Yf.o].f.oe.^f.om
  d0 5f 66 0f 6f 75 e0 58-66 0f 6f 7d f0 c9 41 ff  ._f.ou.Xf.o}..A.
  e3 00 00 00 00 00 00 00-00 00 00 00 00 00 00 55  ...............U
  48 89 e5 41 57 41 56 41-55 41 54 53 48 83 ec 28  H..AWAVAUATSH..(
  89 cb 49 89 d4 48 89 75-d0 49 89 fd 49 bf f8 ff  ..I..H.u.I..I...
  ff ff ff 7f 00 0f 49 be-f8 ff ff ff ff 7f 00 00  ......I.........
 [48]8b 42 20 4c 21 f8 8b-00 a8 01 75 10 49 8b 04  H.B L!.....u.I..	<==
  24 4c 21 f0 48 8b 40 20-4c 21 f8 8b 00 0f ba e0  $L!.H.@ L!......
  1d 0f 83 45 02 00 00 65-8b 0c 25 18 00 00 00 31  ...E...e..%....1
  c0 f0 0f b1 0d fc a0 fb-41 74 11 48 8d 3d f3 a0  ........At.H.=..
  fb 41 be 00 00 05 00 e8-db a4 02 00 49 8b 04 24  .A..........I..$
  48 ff c8 48 83 f8 0f 0f-82 b9 01 00 00 49 8b 44  H..H.........I.D

Binary Images:
       0x101cab000 -        0x1050d2fff io.palmier.pro (0.6.15) <48d055b3-7a7f-3e6e-b276-2f7b698b6d4f> /Applications/PalmierPro-Intel.app/Contents/MacOS/PalmierPro
       0x1084b1000 -        0x108505fff org.sparkle-project.Sparkle (2.9.1) <f56672f5-497f-3e81-8c8c-e431ec8a353e> /Applications/PalmierPro-Intel.app/Contents/Frameworks/Sparkle.framework/Versions/B/Sparkle
       0x1083ef000 -        0x1083f1fff libswiftCompatibilitySpan.dylib (*) <93d1f1ab-cb21-354a-8330-a793916f805c> /Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift-6.2/macosx/libswiftCompatibilitySpan.dylib
       0x11585a000 -        0x115866fff libobjc-trampolines.dylib (*) <72642d3c-0206-38ee-9349-c720aee663ee> /usr/lib/libobjc-trampolines.dylib
       0x13e4ba000 -        0x13e4befff com.apple.audio.AppleHDAHALPlugIn (600.2) <51b2a781-c2ec-3583-b4b8-ef713f8c3fa8> /System/Library/Extensions/AppleHDA.kext/Contents/PlugIns/AppleHDAHALPlugIn.bundle/Contents/MacOS/AppleHDAHALPlugIn
       0x13e4cc000 -        0x13e4cffff com.apple.audio.AppleGFXHDAHALPlugIn (400.1) <1df04112-284c-3aba-bc07-2cda6fc455a9> /System/Library/Extensions/AppleGFXHDA.kext/Contents/PlugIns/AppleGFXHDAHALPlugIn.bundle/Contents/MacOS/AppleGFXHDAHALPlugIn
       0x140145000 -        0x14015bfff com.apple.security.csparser (3.0) <ca9652cd-23f6-3d13-bc26-f7cd365a872f> /System/Library/Frameworks/Security.framework/Versions/A/PlugIns/csparser.bundle/Contents/MacOS/csparser
       0x147af7000 -        0x1484c1fff com.apple.audio.AudioDSPComponents (1.0) <a7cda512-1ee9-3598-9463-a65e5667a33b> /System/Library/Components/AudioDSP.component/Contents/MacOS/AudioDSP
       0x13e541000 -        0x13e686fff com.apple.audio.units.Components (1.14) <abab41f1-0c20-3165-af7d-fd2e7774c65a> /System/Library/Components/CoreAudio.component/Contents/MacOS/CoreAudio
    0x7ff817cb7000 -     0x7ff817cfc05b libobjc.A.dylib (*) <087db838-675b-3bc5-b554-dad42196c77a> /usr/lib/libobjc.A.dylib
    0x7ff81927b000 -     0x7ff81a06cbc9 com.apple.Foundation (6.9) <60f34550-4f92-34f5-9b26-b48d9b2e9a2c> /System/Library/Frameworks/Foundation.framework/Versions/C/Foundation
    0x7ff81bbb5000 -     0x7ff81d105c13 com.apple.AppKit (6.9) <e5a5dc0b-569f-35fb-9803-111f70f97d2b> /System/Library/Frameworks/AppKit.framework/Versions/C/AppKit
    0x7ff817cfd000 -     0x7ff817d976c7 dyld (*) <8d7a2378-0c9a-3c22-bf24-79ab3cf6d207> /usr/lib/dyld
               0x0 - 0xffffffffffffffff ??? (*) <00000000-0000-0000-0000-000000000000> ???
    0x7ff818066000 -     0x7ff8180a2b1f libsystem_kernel.dylib (*) <a1b690f6-953c-34b8-91cc-860786ff5fa1> /usr/lib/system/libsystem_kernel.dylib
    0x7ff818117000 -     0x7ff8185cbfe2 com.apple.CoreFoundation (6.9) <fac0da29-e741-3612-9556-af22c244e02e> /System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation
    0x7ff8180a3000 -     0x7ff8180aefd7 libsystem_pthread.dylib (*) <fa0539b0-b910-38ec-9406-18f7fb96ab75> /usr/lib/system/libsystem_pthread.dylib
    0x7ff82379c000 -     0x7ff8237bfd07 com.apple.audio.caulk (1.0) <a84cc72a-fe0a-3724-a65b-c5b03e47741b> /System/Library/PrivateFrameworks/caulk.framework/Versions/A/caulk
    0x7ff8237c0000 -     0x7ff8239137cc com.apple.CoreMedia (1.0) <74ab136b-d9d1-3ce4-85b4-d0f1268a9d1a> /System/Library/Frameworks/CoreMedia.framework/Versions/A/CoreMedia
    0x7ff8295eb000 -     0x7ff829fad31c com.apple.MediaToolbox (1.0) <91fd6220-e14a-398b-a668-af8fb06d6936> /System/Library/Frameworks/MediaToolbox.framework/Versions/A/MediaToolbox
    0x7ff81d8a5000 -     0x7ff81dc4b472 com.apple.CFNetwork (1.0) <0d182948-284e-366a-9126-1ab0de451883> /System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork
    0x7ff817efc000 -     0x7ff817f43339 libdispatch.dylib (*) <6ca6112a-70c8-39a2-8cfa-da2139709d3c> /usr/lib/system/libdispatch.dylib

External Modification Summary:
  Calls made by other processes targeting this process:
    task_for_pid: 0
    thread_create: 0
    thread_set_state: 0
  Calls made by this process:
    task_for_pid: 0
    thread_create: 0
    thread_set_state: 0
  Calls made by all processes on this machine:
    task_for_pid: 0
    thread_create: 0
    thread_set_state: 0

VM Region Summary:
ReadOnly portion of Libraries: Total=1.4G resident=0K(0%) swapped_out_or_unallocated=1.4G(100%)
Writable regions: Total=4.5G written=0K(0%) resident=0K(0%) swapped_out=0K(0%) unallocated=4.5G(100%)

                                VIRTUAL   REGION 
REGION TYPE                        SIZE    COUNT (non-coalesced) 
===========                     =======  ======= 
Accelerate framework               256K        2 
Activity Tracing                   256K        1 
AttributeGraph Data               1024K        1 
CG image                           148K       21 
CG raster data                    7440K       15 
ColorSync                          284K       38 
CoreAnimation                     4916K      183 
CoreGraphics                        20K        4 
CoreMedia memory pool               32K        1 
CoreUI image data                 1248K       20 
Foundation                         160K        3 
IOKit                             7940K        1 
Image IO                          4468K        2 
Kernel Alloc Once                    8K        1 
MALLOC                             4.3G      202 
MALLOC guard page                  120K       30 
STACK GUARD                       56.1M       35 
Stack                             25.3M       35 
VM_ALLOCATE                       96.1M     1689 
__CTF                               824        1 
__DATA                            37.1M      975 
__DATA_CONST                     105.8M      991 
__DATA_DIRTY                      2587K      342 
__FONT_DATA                        2352        1 
__INFO_FILTER                         8        1 
__LINKEDIT                       210.6M       11 
__OBJC_RO                         61.3M        1 
__OBJC_RW                         2396K        2 
__TEXT                             1.2G     1009 
__TPRO_CONST                         16        2 
libnetwork                         640K       16 
mapped file                      900.7M      351 
shared memory                     1824K       20 
===========                     =======  ======= 
TOTAL                              7.0G     6007 



-----------
Full Report
-----------

{"app_name":"PalmierPro","timestamp":"2026-08-11 15:42:11.00 +0300","app_version":"0.6.15","slice_uuid":"48d055b3-7a7f-3e6e-b276-2f7b698b6d4f","build_version":"76","platform":1,"bundleID":"io.palmier.pro","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.7.7 (24G720)","roots_installed":0,"name":"PalmierPro","incident_id":"8C7B24B3-E9DC-4FEC-BF38-6543D255957E"}
{
  "uptime" : 25000,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "MacPro7,1",
  "coalitionID" : 2052,
  "osVersion" : {
    "train" : "macOS 15.7.7",
    "build" : "24G720",
    "releaseType" : "User"
  },
  "captureTime" : "2026-08-11 15:41:54.0472 +0300",
  "codeSigningMonitor" : 0,
  "incident" : "8C7B24B3-E9DC-4FEC-BF38-6543D255957E",
  "pid" : 1785,
  "cpuType" : "X86-64",
  "roots_installed" : 0,
  "bug_type" : "309",
  "procLaunch" : "2026-08-11 15:32:14.9025 +0300",
  "procStartAbsTime" : 24734282515397,
  "procExitAbsTime" : 25313278769652,
  "procName" : "PalmierPro",
  "procPath" : "\/Applications\/PalmierPro-Intel.app\/Contents\/MacOS\/PalmierPro",
  "bundleInfo" : {"CFBundleShortVersionString":"0.6.15","CFBundleVersion":"76","CFBundleIdentifier":"io.palmier.pro"},
  "storeInfo" : {"deviceIdentifierForVendor":"F6EBAA26-3327-55D1-A605-A7E4B8D577EE","thirdParty":true},
  "parentProc" : "launchd",
  "parentPid" : 1,
  "coalitionName" : "io.palmier.pro",
  "crashReporterKey" : "F7EBC8CF-0A4A-F378-A1F3-97ED47AB1C71",
  "appleIntelligenceStatus" : {"state":"unavailable","reasons":["deviceNotCapable"]},
  "codeSigningID" : "io.palmier.pro",
  "codeSigningTeamID" : "",
  "codeSigningFlags" : 570425345,
  "codeSigningValidationCategory" : 10,
  "codeSigningTrustLevel" : 4294967295,
  "codeSigningAuxiliaryInfo" : 0,
  "bootSessionUUID" : "C3F549F3-2B74-4508-AE0E-4903D26CF7B4",
  "sip" : "disabled",
  "vmRegionInfo" : "0x7fc860c5b50 is not in any region.  Bytes after previous region: 8774670244689  Bytes before following region: 96771954156720\n      REGION TYPE                    START - END         [ VSIZE] PRT\/MAX SHRMOD  REGION DETAIL\n      mapped file                 182f0c000-182f20000    [   80K] rw-\/rwx SM=S\/A  Object_id=c9b0343f\n--->  GAP OF 0x5ffe7d0e0000 BYTES\n      MALLOC_NANO              600000000000-600020000000 [512.0M] rw-\/rwx SM=PRV  ",
  "exception" : {"codes":"0x0000000000000001, 0x000007fc860c5b50","rawCodes":[1,8781162109776],"type":"EXC_BAD_ACCESS","signal":"SIGSEGV","subtype":"KERN_INVALID_ADDRESS at 0x000007fc860c5b50"},
  "vmregioninfo" : "0x7fc860c5b50 is not in any region.  Bytes after previous region: 8774670244689  Bytes before following region: 96771954156720\n      REGION TYPE                    START - END         [ VSIZE] PRT\/MAX SHRMOD  REGION DETAIL\n      mapped file                 182f0c000-182f20000    [   80K] rw-\/rwx SM=S\/A  Object_id=c9b0343f\n--->  GAP OF 0x5ffe7d0e0000 BYTES\n      MALLOC_NANO              600000000000-600020000000 [512.0M] rw-\/rwx SM=PRV  ",
  "extMods" : {"caller":{"thread_create":0,"thread_set_state":0,"task_for_pid":0},"system":{"thread_create":0,"thread_set_state":0,"task_for_pid":0},"targeted":{"thread_create":0,"thread_set_state":0,"task_for_pid":0},"warnings":0},
  "faultingThread" : 0,
  "threads" : [{"triggered":true,"id":1235783,"instructionState":{"instructionStream":{"bytes":[89,102,15,111,93,176,102,15,111,101,192,94,102,15,111,109,208,95,102,15,111,117,224,88,102,15,111,125,240,201,65,255,227,0,0,0,0,0,0,0,0,0,0,0,0,0,0,85,72,137,229,65,87,65,86,65,85,65,84,83,72,131,236,40,137,203,73,137,212,72,137,117,208,73,137,253,73,191,248,255,255,255,255,127,0,15,73,190,248,255,255,255,255,127,0,0,72,139,66,32,76,33,248,139,0,168,1,117,16,73,139,4,36,76,33,240,72,139,64,32,76,33,248,139,0,15,186,224,29,15,131,69,2,0,0,101,139,12,37,24,0,0,0,49,192,240,15,177,13,252,160,251,65,116,17,72,141,61,243,160,251,65,190,0,0,5,0,232,219,164,2,0,73,139,4,36,72,255,200,72,131,248,15,15,130,185,1,0,0,73,139,68],"offset":96}},"threadState":{"r13":{"value":140498594246784},"rax":{"value":140498594246784},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140737488355320},"rsi":{"value":140704058727044,"objc-selector":"_undoRedoTextOperation:"},"r8":{"value":140498731958328},"cr2":{"value":0},"rdx":{"value":8781162109744},"r10":{"value":8781162109744},"r9":{"value":140498591598880},"r15":{"value":1081004648057274360},"rbx":{"value":3},"trap":{"value":133},"err":{"value":33554616},"r11":{"value":140704058727044,"objc-selector":"_undoRedoTextOperation:"},"rip":{"value":140703527855243,"matchesCrashFrame":1},"rbp":{"value":140702023761424},"rsp":{"value":140702023761344},"r12":{"value":8781162109744},"rcx":{"value":3},"flavor":"x86_THREAD_STATE","rdi":{"value":140498594246784}},"queue":"com.apple.main-thread","frames":[{"imageOffset":29835,"symbol":"lookUpImpOrForward","symbolLocation":49,"imageIndex":9},{"imageOffset":27739,"symbol":"_objc_msgSend_uncached","symbolLocation":75,"imageIndex":9},{"imageOffset":1151076,"symbol":"-[_NSUndoStack popAndInvoke]","symbolLocation":192,"imageIndex":10},{"imageOffset":1150402,"symbol":"-[NSUndoManager undoNestedGroup]","symbolLocation":343,"imageIndex":10},{"imageOffset":2243238,"symbol":"-[NSApplication(NSResponder) sendAction:to:from:]","symbolLocation":444,"imageIndex":11},{"imageOffset":3203967,"symbol":"-[NSMenuItem _corePerformAction]","symbolLocation":455,"imageIndex":11},{"imageOffset":11528633,"symbol":"_NSMenuPerformActionWithHighlighting","symbolLocation":185,"imageIndex":11},{"imageOffset":9499225,"symbol":"-[NSMenu _performKeyEquivalentForItemAtIndex:]","symbolLocation":90,"imageIndex":11},{"imageOffset":3199075,"symbol":"-[NSMenu performKeyEquivalent:]","symbolLocation":411,"imageIndex":11},{"imageOffset":11332172,"symbol":"routeKeyEquivalent","symbolLocation":665,"imageIndex":11},{"imageOffset":11320586,"symbol":"-[NSApplication(NSEventRouting) sendEvent:]","symbolLocation":818,"imageIndex":11},{"imageOffset":6487079,"symbol":"-[NSApplication _handleEvent:]","symbolLocation":65,"imageIndex":11},{"imageOffset":200405,"symbol":"-[NSApplication run]","symbolLocation":654,"imageIndex":11},{"imageOffset":35537427,"sourceLine":18,"sourceFile":"main.swift","symbol":"PalmierPro_main","imageIndex":0,"symbolLocation":451},{"imageOffset":25904,"symbol":"start","symbolLocation":3056,"imageIndex":12}]},{"id":1235967,"name":"com.apple.NSEventThread","threadState":{"r13":{"value":21592279046},"rax":{"value":268451845},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":255099582545920},"rsi":{"value":21592279046},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":8589934592},"r10":{"value":255099582545920},"r9":{"value":255099582545920},"r15":{"value":2},"rbx":{"value":123145330925680},"trap":{"value":133},"err":{"value":16777263},"r11":{"value":518},"rip":{"value":140703531690826},"rbp":{"value":123145330925520},"rsp":{"value":123145330925416},"r12":{"value":255099582545920},"rcx":{"value":123145330925416},"flavor":"x86_THREAD_STATE","rdi":{"value":123145330925680}},"frames":[{"imageOffset":2890,"symbol":"mach_msg2_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":63164,"symbol":"mach_msg2_internal","symbolLocation":83,"imageIndex":14},{"imageOffset":31683,"symbol":"mach_msg_overwrite","symbolLocation":574,"imageIndex":14},{"imageOffset":3643,"symbol":"mach_msg","symbolLocation":19,"imageIndex":14},{"imageOffset":506754,"symbol":"__CFRunLoopServiceMachPort","symbolLocation":145,"imageIndex":15},{"imageOffset":501199,"symbol":"__CFRunLoopRun","symbolLocation":1430,"imageIndex":15},{"imageOffset":498178,"symbol":"CFRunLoopRunSpecific","symbolLocation":536,"imageIndex":15},{"imageOffset":1657343,"symbol":"_NSEventThread","symbolLocation":127,"imageIndex":11},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1236163,"name":"caulk.messenger.shared:17","threadState":{"r13":{"value":0},"rax":{"value":14},"rflags":{"value":515},"cpu":{"value":0},"r14":{"value":105553148599232},"rsi":{"value":105553154958688},"r8":{"value":105553154958688},"cr2":{"value":0},"rdx":{"value":10},"r10":{"value":0},"r9":{"value":25},"r15":{"value":0},"rbx":{"value":105553148599041},"trap":{"value":133},"err":{"value":16777252},"r11":{"value":515},"rip":{"value":140703531690694},"rbp":{"value":123145343270768},"rsp":{"value":123145343270728},"r12":{"value":0},"rcx":{"value":123145343270728},"flavor":"x86_THREAD_STATE","rdi":{"value":104459}},"frames":[{"imageOffset":2758,"symbol":"semaphore_wait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":6722,"symbol":"caulk::semaphore::timed_wait(double)","symbolLocation":158,"imageIndex":17},{"imageOffset":6500,"symbol":"caulk::concurrent::details::worker_thread::run()","symbolLocation":30,"imageIndex":17},{"imageOffset":5800,"symbol":"void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*)","symbolLocation":41,"imageIndex":17},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1236164,"name":"caulk.messenger.shared:high","threadState":{"r13":{"value":0},"rax":{"value":14},"rflags":{"value":515},"cpu":{"value":0},"r14":{"value":105553148599648},"rsi":{"value":104707},"r8":{"value":4294967295},"cr2":{"value":0},"rdx":{"value":104707},"r10":{"value":104707},"r9":{"value":0},"r15":{"value":0},"rbx":{"value":105553148599553},"trap":{"value":133},"err":{"value":16777252},"r11":{"value":515},"rip":{"value":140703531690694},"rbp":{"value":123145343807344},"rsp":{"value":123145343807304},"r12":{"value":0},"rcx":{"value":123145343807304},"flavor":"x86_THREAD_STATE","rdi":{"value":113923}},"frames":[{"imageOffset":2758,"symbol":"semaphore_wait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":6722,"symbol":"caulk::semaphore::timed_wait(double)","symbolLocation":158,"imageIndex":17},{"imageOffset":6500,"symbol":"caulk::concurrent::details::worker_thread::run()","symbolLocation":30,"imageIndex":17},{"imageOffset":5800,"symbol":"void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*)","symbolLocation":41,"imageIndex":17},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1236201,"name":"com.apple.coremedia.imagequeue.coreanimation.common","threadState":{"r13":{"value":8262834179628032},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553117187944},"rsi":{"value":8262834179628032},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":1921024},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":1921024},"rbx":{"value":123145345953792},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145345953184},"rsp":{"value":123145345953032},"r12":{"value":123145345953056},"rcx":{"value":123145345953032},"flavor":"x86_THREAD_STATE","rdi":{"value":105553117187944}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":118429,"symbol":"WaitOnConditionTimed","symbolLocation":78,"imageIndex":18},{"imageOffset":39416,"symbol":"FigSemaphoreWaitRelative","symbolLocation":136,"imageIndex":18},{"imageOffset":2699754,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1236570,"name":"caulk::deferred_logger","threadState":{"r13":{"value":0},"rax":{"value":14},"rflags":{"value":515},"cpu":{"value":0},"r14":{"value":105553144803416},"rsi":{"value":105553117220129},"r8":{"value":105553117220129},"cr2":{"value":0},"rdx":{"value":7},"r10":{"value":1},"r9":{"value":22},"r15":{"value":0},"rbx":{"value":105553144803329},"trap":{"value":133},"err":{"value":16777252},"r11":{"value":515},"rip":{"value":140703531690694},"rbp":{"value":123145341124464},"rsp":{"value":123145341124424},"r12":{"value":0},"rcx":{"value":123145341124424},"flavor":"x86_THREAD_STATE","rdi":{"value":105759}},"frames":[{"imageOffset":2758,"symbol":"semaphore_wait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":6722,"symbol":"caulk::semaphore::timed_wait(double)","symbolLocation":158,"imageIndex":17},{"imageOffset":6500,"symbol":"caulk::concurrent::details::worker_thread::run()","symbolLocation":30,"imageIndex":17},{"imageOffset":5800,"symbol":"void* caulk::thread_proxy<std::__1::tuple<caulk::thread::attributes, void (caulk::concurrent::details::worker_thread::*)(), std::__1::tuple<caulk::concurrent::details::worker_thread*>>>(void*)","symbolLocation":41,"imageIndex":17},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1238730,"name":"com.apple.NSURLConnectionLoader","threadState":{"r13":{"value":21592279046},"rax":{"value":268451845},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":402846457528320},"rsi":{"value":21592279046},"r8":{"value":27006032},"cr2":{"value":0},"rdx":{"value":8589934592},"r10":{"value":402846457528320},"r9":{"value":402846457528320},"r15":{"value":2},"rbx":{"value":123145329851712},"trap":{"value":133},"err":{"value":16777263},"r11":{"value":518},"rip":{"value":140703531690826},"rbp":{"value":123145329851552},"rsp":{"value":123145329851448},"r12":{"value":402846457528320},"rcx":{"value":123145329851448},"flavor":"x86_THREAD_STATE","rdi":{"value":123145329851712}},"frames":[{"imageOffset":2890,"symbol":"mach_msg2_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":63164,"symbol":"mach_msg2_internal","symbolLocation":83,"imageIndex":14},{"imageOffset":31683,"symbol":"mach_msg_overwrite","symbolLocation":574,"imageIndex":14},{"imageOffset":3643,"symbol":"mach_msg","symbolLocation":19,"imageIndex":14},{"imageOffset":506754,"symbol":"__CFRunLoopServiceMachPort","symbolLocation":145,"imageIndex":15},{"imageOffset":501199,"symbol":"__CFRunLoopRun","symbolLocation":1430,"imageIndex":15},{"imageOffset":498178,"symbol":"CFRunLoopRunSpecific","symbolLocation":536,"imageIndex":15},{"imageOffset":2353144,"symbol":"+[__CFN_CoreSchedulingSetRunnable _run:]","symbolLocation":447,"imageIndex":20},{"imageOffset":347433,"symbol":"__NSThread__start__","symbolLocation":1014,"imageIndex":10},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1253490,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":1},"rsi":{"value":205083},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145328259072},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":123145328782200},"rbx":{"value":123145328783360},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145328783360},"r12":{"value":5128198},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145328783360}}},{"id":1265239,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":1},"rsi":{"value":253711},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145328795648},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":123145329318776},"rbx":{"value":123145329319936},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145329319936},"r12":{"value":5193734},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145329319936}}},{"id":1266212,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":1},"rsi":{"value":184451},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145338990592},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":123145339513720},"rbx":{"value":123145339514880},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145339514880},"r12":{"value":5193734},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145339514880}}},{"id":1267939,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":0},"rsi":{"value":222511},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145329868800},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":0},"rbx":{"value":123145330393088},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145330393088},"r12":{"value":134217728},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145330393088}}},{"id":1267940,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":1},"rsi":{"value":124463},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145330941952},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":123145331465080},"rbx":{"value":123145331466240},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145331466240},"r12":{"value":5193733},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145331466240}}},{"id":1269492,"name":"com.apple.coremedia.rootQueue.fP-45.mP-47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498594118144},"rsi":{"value":4294967162856013828},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999969},"r10":{"value":4999999969},"r9":{"value":145},"r15":{"value":1000000000},"rbx":{"value":25318092816958},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145332002624},"rsp":{"value":123145332002584},"r12":{"value":0},"rcx":{"value":123145332002584},"flavor":"x86_THREAD_STATE","rdi":{"value":212227}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269493,"name":"com.apple.coremedia.rootQueue.fP-47.mP-47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498723734896},"rsi":{"value":4294966690409611268},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999859},"r10":{"value":4999999859},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318084512145},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145332539200},"rsp":{"value":123145332539160},"r12":{"value":0},"rcx":{"value":123145332539160},"flavor":"x86_THREAD_STATE","rdi":{"value":102419}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269494,"name":"com.apple.coremedia.rootQueue.fP-47.mP-47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498723734896},"rsi":{"value":4294967158561046532},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999968},"r10":{"value":4999999968},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318089779000},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145333075776},"rsp":{"value":123145333075736},"r12":{"value":0},"rcx":{"value":123145333075736},"flavor":"x86_THREAD_STATE","rdi":{"value":102419}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269495,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294967008237191172},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999933},"r10":{"value":4999999933},"r9":{"value":128},"r15":{"value":1000000000},"rbx":{"value":25316228593503},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145333612352},"rsp":{"value":123145333612312},"r12":{"value":0},"rcx":{"value":123145333612312},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269496,"frames":[{"imageOffset":6196,"symbol":"start_wqthread","symbolLocation":0,"imageIndex":16}],"threadState":{"r13":{"value":0},"rax":{"value":33554800},"rflags":{"value":512},"cpu":{"value":0},"r14":{"value":1},"rsi":{"value":225955},"r8":{"value":409604},"cr2":{"value":0},"rdx":{"value":123145333624832},"r10":{"value":0},"r9":{"value":18446744073709551615},"r15":{"value":123145334147960},"rbx":{"value":123145334149120},"trap":{"value":133},"err":{"value":33554800},"r11":{"value":582},"rip":{"value":140703531943988},"rbp":{"value":0},"rsp":{"value":123145334149120},"r12":{"value":5193733},"rcx":{"value":0},"flavor":"x86_THREAD_STATE","rdi":{"value":123145334149120}}},{"id":1269497,"name":"com.apple.coremedia.sharedRootQueue.50","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498169108592},"rsi":{"value":4294966849323401220},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999896},"r10":{"value":4999999896},"r9":{"value":203},"r15":{"value":1000000000},"rbx":{"value":25318089430578},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145334685504},"rsp":{"value":123145334685464},"r12":{"value":0},"rcx":{"value":123145334685464},"flavor":"x86_THREAD_STATE","rdi":{"value":211459}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269499,"name":"com.apple.coremedia.sharedRootQueue.48","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140496502540016},"rsi":{"value":4294967038301962244},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999940},"r10":{"value":4999999940},"r9":{"value":128},"r15":{"value":1000000000},"rbx":{"value":25318085152281},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145335222080},"rsp":{"value":123145335222040},"r12":{"value":0},"rcx":{"value":123145335222040},"flavor":"x86_THREAD_STATE","rdi":{"value":130311}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269503,"name":"com.apple.coremedia.sharedRootQueue.49","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140496502540336},"rsi":{"value":4294966956697583620},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999921},"r10":{"value":4999999921},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318070908533},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145335758656},"rsp":{"value":123145335758616},"r12":{"value":0},"rcx":{"value":123145335758616},"flavor":"x86_THREAD_STATE","rdi":{"value":96259}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269505,"name":"com.apple.coremedia.sharedRootQueue.48","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140496502540016},"rsi":{"value":4294966780603924484},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999880},"r10":{"value":4999999880},"r9":{"value":3913336896},"r15":{"value":1000000000},"rbx":{"value":25318069561280},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145336295232},"rsp":{"value":123145336295192},"r12":{"value":0},"rcx":{"value":123145336295192},"flavor":"x86_THREAD_STATE","rdi":{"value":130311}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269506,"name":"com.apple.coremedia.sharedRootQueue.49","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140496502540336},"rsi":{"value":4294966995352289284},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999930},"r10":{"value":4999999930},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318066816155},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145336831808},"rsp":{"value":123145336831768},"r12":{"value":0},"rcx":{"value":123145336831768},"flavor":"x86_THREAD_STATE","rdi":{"value":96259}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269507,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294967197215752196},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999977},"r10":{"value":4999999977},"r9":{"value":253968},"r15":{"value":1000000000},"rbx":{"value":25316228586036},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145337368384},"rsp":{"value":123145337368344},"r12":{"value":0},"rcx":{"value":123145337368344},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269508,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294967068366733316},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999947},"r10":{"value":4999999947},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318084573531},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145337904960},"rsp":{"value":123145337904920},"r12":{"value":0},"rcx":{"value":123145337904920},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269509,"name":"com.apple.coremedia.sharedRootQueue.49","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140496502540336},"rsi":{"value":4294967201510719492},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999978},"r10":{"value":4999999978},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318070937120},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145338441536},"rsp":{"value":123145338441496},"r12":{"value":0},"rcx":{"value":123145338441496},"flavor":"x86_THREAD_STATE","rdi":{"value":96259}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269513,"name":"com.apple.coremedia.rootQueue.fP-48.mP-47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498437388784},"rsi":{"value":4294967021122093060},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999936},"r10":{"value":4999999936},"r9":{"value":127},"r15":{"value":1000000000},"rbx":{"value":25318072900952},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145338978112},"rsp":{"value":123145338978072},"r12":{"value":0},"rcx":{"value":123145338978072},"flavor":"x86_THREAD_STATE","rdi":{"value":189955}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269514,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294967094136537092},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999953},"r10":{"value":4999999953},"r9":{"value":1023},"r15":{"value":1000000000},"rbx":{"value":25318072969675},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145340051264},"rsp":{"value":123145340051224},"r12":{"value":0},"rcx":{"value":123145340051224},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269515,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":514},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294966952402616324},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999920},"r10":{"value":4999999920},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318089903283},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":514},"rip":{"value":140703531690718},"rbp":{"value":123145340587840},"rsp":{"value":123145340587800},"r12":{"value":0},"rcx":{"value":123145340587800},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269530,"name":"com.apple.coremedia.rootQueue.fP-47.mP-47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498723734896},"rsi":{"value":4294966982467387396},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999927},"r10":{"value":4999999927},"r9":{"value":255},"r15":{"value":1000000000},"rbx":{"value":25318089755174},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145341660992},"rsp":{"value":123145341660952},"r12":{"value":0},"rcx":{"value":123145341660952},"flavor":"x86_THREAD_STATE","rdi":{"value":102419}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269531,"name":"com.apple.coremedia.sharedRootQueue.47","threadState":{"r13":{"value":18446744071411073023},"rax":{"value":14},"rflags":{"value":518},"cpu":{"value":0},"r14":{"value":140498590469344},"rsi":{"value":4294966827848564740},"r8":{"value":1},"cr2":{"value":0},"rdx":{"value":999999891},"r10":{"value":4999999891},"r9":{"value":203},"r15":{"value":1000000000},"rbx":{"value":25318109580661},"trap":{"value":133},"err":{"value":16777254},"r11":{"value":518},"rip":{"value":140703531690718},"rbp":{"value":123145342197568},"rsp":{"value":123145342197528},"r12":{"value":0},"rcx":{"value":123145342197528},"flavor":"x86_THREAD_STATE","rdi":{"value":78347}},"frames":[{"imageOffset":2782,"symbol":"semaphore_timedwait_trap","symbolLocation":10,"imageIndex":14},{"imageOffset":195675,"symbol":"_dispatch_sema4_timedwait","symbolLocation":52,"imageIndex":21},{"imageOffset":12446,"symbol":"_dispatch_semaphore_wait_slow","symbolLocation":58,"imageIndex":21},{"imageOffset":68024,"symbol":"_dispatch_worker_thread","symbolLocation":322,"imageIndex":21},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269665,"name":"com.apple.coremedia.videoprocessor","threadState":{"r13":{"value":2203318223616},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553185326024},"rsi":{"value":2203318223616},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":512},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":512},"rbx":{"value":123145342734336},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145342733776},"rsp":{"value":123145342733624},"r12":{"value":123145342733648},"rcx":{"value":123145342733624},"flavor":"x86_THREAD_STATE","rdi":{"value":105553185326024}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":122988,"symbol":"WaitOnCondition","symbolLocation":11,"imageIndex":18},{"imageOffset":39423,"symbol":"FigSemaphoreWaitRelative","symbolLocation":143,"imageIndex":18},{"imageOffset":2672124,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269666,"name":"com.apple.coremedia.videomediaconverter","threadState":{"r13":{"value":2203318223616},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553185326120},"rsi":{"value":2203318223616},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":512},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":512},"rbx":{"value":123145344344064},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145344343504},"rsp":{"value":123145344343352},"r12":{"value":123145344343376},"rcx":{"value":123145344343352},"flavor":"x86_THREAD_STATE","rdi":{"value":105553185326120}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":122988,"symbol":"WaitOnCondition","symbolLocation":11,"imageIndex":18},{"imageOffset":39423,"symbol":"FigSemaphoreWaitRelative","symbolLocation":143,"imageIndex":18},{"imageOffset":2672124,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269667,"name":"com.apple.coremedia.videomediaconverter","threadState":{"r13":{"value":2203318223616},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553184795816},"rsi":{"value":2203318223616},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":512},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":512},"rbx":{"value":123145344880640},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145344880080},"rsp":{"value":123145344879928},"r12":{"value":123145344879952},"rcx":{"value":123145344879928},"flavor":"x86_THREAD_STATE","rdi":{"value":105553184795816}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":122988,"symbol":"WaitOnCondition","symbolLocation":11,"imageIndex":18},{"imageOffset":39423,"symbol":"FigSemaphoreWaitRelative","symbolLocation":143,"imageIndex":18},{"imageOffset":2672124,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269670,"name":"com.apple.coremedia.videomentor","threadState":{"r13":{"value":2203318223616},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553184557416},"rsi":{"value":2203318223616},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":512},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":512},"rbx":{"value":123145345417216},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145345415696},"rsp":{"value":123145345415544},"r12":{"value":123145345415568},"rcx":{"value":123145345415544},"flavor":"x86_THREAD_STATE","rdi":{"value":105553184557416}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":122988,"symbol":"WaitOnCondition","symbolLocation":11,"imageIndex":18},{"imageOffset":39423,"symbol":"FigSemaphoreWaitRelative","symbolLocation":143,"imageIndex":18},{"imageOffset":1398292,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]},{"id":1269671,"name":"com.apple.coremedia.videomentor","threadState":{"r13":{"value":2203318223616},"rax":{"value":260},"rflags":{"value":583},"cpu":{"value":0},"r14":{"value":105553184557032},"rsi":{"value":2203318223616},"r8":{"value":0},"cr2":{"value":0},"rdx":{"value":512},"r10":{"value":0},"r9":{"value":65704},"r15":{"value":512},"rbx":{"value":123145346490368},"trap":{"value":133},"err":{"value":33554737},"r11":{"value":582},"rip":{"value":140703531702006},"rbp":{"value":123145346488848},"rsp":{"value":123145346488696},"r12":{"value":123145346488720},"rcx":{"value":123145346488696},"flavor":"x86_THREAD_STATE","rdi":{"value":105553184557032}},"frames":[{"imageOffset":14070,"symbol":"__psynch_cvwait","symbolLocation":10,"imageIndex":14},{"imageOffset":25262,"symbol":"_pthread_cond_wait","symbolLocation":988,"imageIndex":16},{"imageOffset":122988,"symbol":"WaitOnCondition","symbolLocation":11,"imageIndex":18},{"imageOffset":39423,"symbol":"FigSemaphoreWaitRelative","symbolLocation":143,"imageIndex":18},{"imageOffset":1398292,"imageIndex":19},{"imageOffset":117597,"symbol":"figThreadMain","symbolLocation":237,"imageIndex":18},{"imageOffset":24069,"symbol":"_pthread_start","symbolLocation":115,"imageIndex":16},{"imageOffset":6231,"symbol":"thread_start","symbolLocation":15,"imageIndex":16}]}],
  "usedImages" : [
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 4325027840,
    "CFBundleShortVersionString" : "0.6.15",
    "CFBundleIdentifier" : "io.palmier.pro",
    "size" : 54689792,
    "uuid" : "48d055b3-7a7f-3e6e-b276-2f7b698b6d4f",
    "path" : "\/Applications\/PalmierPro-Intel.app\/Contents\/MacOS\/PalmierPro",
    "name" : "PalmierPro",
    "CFBundleVersion" : "76"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 4434104320,
    "CFBundleShortVersionString" : "2.9.1",
    "CFBundleIdentifier" : "org.sparkle-project.Sparkle",
    "size" : 348160,
    "uuid" : "f56672f5-497f-3e81-8c8c-e431ec8a353e",
    "path" : "\/Applications\/PalmierPro-Intel.app\/Contents\/Frameworks\/Sparkle.framework\/Versions\/B\/Sparkle",
    "name" : "Sparkle",
    "CFBundleVersion" : "2054"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 4433309696,
    "size" : 12288,
    "uuid" : "93d1f1ab-cb21-354a-8330-a793916f805c",
    "path" : "\/Applications\/Xcode.app\/Contents\/Developer\/Toolchains\/XcodeDefault.xctoolchain\/usr\/lib\/swift-6.2\/macosx\/libswiftCompatibilitySpan.dylib",
    "name" : "libswiftCompatibilitySpan.dylib"
  },
  {
    "source" : "P",
    "arch" : "x86_64h",
    "base" : 4656046080,
    "size" : 53248,
    "uuid" : "72642d3c-0206-38ee-9349-c720aee663ee",
    "path" : "\/usr\/lib\/libobjc-trampolines.dylib",
    "name" : "libobjc-trampolines.dylib"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 5340110848,
    "CFBundleShortVersionString" : "600.2",
    "CFBundleIdentifier" : "com.apple.audio.AppleHDAHALPlugIn",
    "size" : 20480,
    "uuid" : "51b2a781-c2ec-3583-b4b8-ef713f8c3fa8",
    "path" : "\/System\/Library\/Extensions\/AppleHDA.kext\/Contents\/PlugIns\/AppleHDAHALPlugIn.bundle\/Contents\/MacOS\/AppleHDAHALPlugIn",
    "name" : "AppleHDAHALPlugIn",
    "CFBundleVersion" : "600.2"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 5340184576,
    "CFBundleShortVersionString" : "400.1",
    "CFBundleIdentifier" : "com.apple.audio.AppleGFXHDAHALPlugIn",
    "size" : 16384,
    "uuid" : "1df04112-284c-3aba-bc07-2cda6fc455a9",
    "path" : "\/System\/Library\/Extensions\/AppleGFXHDA.kext\/Contents\/PlugIns\/AppleGFXHDAHALPlugIn.bundle\/Contents\/MacOS\/AppleGFXHDAHALPlugIn",
    "name" : "AppleGFXHDAHALPlugIn",
    "CFBundleVersion" : "400.1"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 5370040320,
    "CFBundleShortVersionString" : "3.0",
    "CFBundleIdentifier" : "com.apple.security.csparser",
    "size" : 94208,
    "uuid" : "ca9652cd-23f6-3d13-bc26-f7cd365a872f",
    "path" : "\/System\/Library\/Frameworks\/Security.framework\/Versions\/A\/PlugIns\/csparser.bundle\/Contents\/MacOS\/csparser",
    "name" : "csparser",
    "CFBundleVersion" : "61439.140.12.705.1"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 5497647104,
    "CFBundleShortVersionString" : "1.0",
    "CFBundleIdentifier" : "com.apple.audio.AudioDSPComponents",
    "size" : 10268672,
    "uuid" : "a7cda512-1ee9-3598-9463-a65e5667a33b",
    "path" : "\/System\/Library\/Components\/AudioDSP.component\/Contents\/MacOS\/AudioDSP",
    "name" : "AudioDSP",
    "CFBundleVersion" : "1"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 5340663808,
    "CFBundleShortVersionString" : "1.14",
    "CFBundleIdentifier" : "com.apple.audio.units.Components",
    "size" : 1335296,
    "uuid" : "abab41f1-0c20-3165-af7d-fd2e7774c65a",
    "path" : "\/System\/Library\/Components\/CoreAudio.component\/Contents\/MacOS\/CoreAudio",
    "name" : "CoreAudio",
    "CFBundleVersion" : "1.14"
  },
  {
    "source" : "P",
    "arch" : "x86_64h",
    "base" : 140703527825408,
    "size" : 282716,
    "uuid" : "087db838-675b-3bc5-b554-dad42196c77a",
    "path" : "\/usr\/lib\/libobjc.A.dylib",
    "name" : "libobjc.A.dylib"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703550648320,
    "CFBundleShortVersionString" : "6.9",
    "CFBundleIdentifier" : "com.apple.Foundation",
    "size" : 14621642,
    "uuid" : "60f34550-4f92-34f5-9b26-b48d9b2e9a2c",
    "path" : "\/System\/Library\/Frameworks\/Foundation.framework\/Versions\/C\/Foundation",
    "name" : "Foundation",
    "CFBundleVersion" : "3603.1.408"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703593877504,
    "CFBundleShortVersionString" : "6.9",
    "CFBundleIdentifier" : "com.apple.AppKit",
    "size" : 22350868,
    "uuid" : "e5a5dc0b-569f-35fb-9803-111f70f97d2b",
    "path" : "\/System\/Library\/Frameworks\/AppKit.framework\/Versions\/C\/AppKit",
    "name" : "AppKit",
    "CFBundleVersion" : "2575.70.56"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703528112128,
    "size" : 632520,
    "uuid" : "8d7a2378-0c9a-3c22-bf24-79ab3cf6d207",
    "path" : "\/usr\/lib\/dyld",
    "name" : "dyld"
  },
  {
    "size" : 0,
    "source" : "A",
    "base" : 0,
    "uuid" : "00000000-0000-0000-0000-000000000000"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703531687936,
    "size" : 248608,
    "uuid" : "a1b690f6-953c-34b8-91cc-860786ff5fa1",
    "path" : "\/usr\/lib\/system\/libsystem_kernel.dylib",
    "name" : "libsystem_kernel.dylib"
  },
  {
    "source" : "P",
    "arch" : "x86_64h",
    "base" : 140703532412928,
    "CFBundleShortVersionString" : "6.9",
    "CFBundleIdentifier" : "com.apple.CoreFoundation",
    "size" : 4935651,
    "uuid" : "fac0da29-e741-3612-9556-af22c244e02e",
    "path" : "\/System\/Library\/Frameworks\/CoreFoundation.framework\/Versions\/A\/CoreFoundation",
    "name" : "CoreFoundation",
    "CFBundleVersion" : "3603.1.408"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703531937792,
    "size" : 49112,
    "uuid" : "fa0539b0-b910-38ec-9406-18f7fb96ab75",
    "path" : "\/usr\/lib\/system\/libsystem_pthread.dylib",
    "name" : "libsystem_pthread.dylib"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703723798528,
    "CFBundleShortVersionString" : "1.0",
    "CFBundleIdentifier" : "com.apple.audio.caulk",
    "size" : 146696,
    "uuid" : "a84cc72a-fe0a-3724-a65b-c5b03e47741b",
    "path" : "\/System\/Library\/PrivateFrameworks\/caulk.framework\/Versions\/A\/caulk",
    "name" : "caulk"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703723945984,
    "CFBundleShortVersionString" : "1.0",
    "CFBundleIdentifier" : "com.apple.CoreMedia",
    "size" : 1390541,
    "uuid" : "74ab136b-d9d1-3ce4-85b4-d0f1268a9d1a",
    "path" : "\/System\/Library\/Frameworks\/CoreMedia.framework\/Versions\/A\/CoreMedia",
    "name" : "CoreMedia",
    "CFBundleVersion" : "3235.14.105.5"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703822688256,
    "CFBundleShortVersionString" : "1.0",
    "CFBundleIdentifier" : "com.apple.MediaToolbox",
    "size" : 10232605,
    "uuid" : "91fd6220-e14a-398b-a668-af8fb06d6936",
    "path" : "\/System\/Library\/Frameworks\/MediaToolbox.framework\/Versions\/A\/MediaToolbox",
    "name" : "MediaToolbox",
    "CFBundleVersion" : "3235.14.105.5"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703624220672,
    "CFBundleShortVersionString" : "1.0",
    "CFBundleIdentifier" : "com.apple.CFNetwork",
    "size" : 3826803,
    "uuid" : "0d182948-284e-366a-9126-1ab0de451883",
    "path" : "\/System\/Library\/Frameworks\/CFNetwork.framework\/Versions\/A\/CFNetwork",
    "name" : "CFNetwork",
    "CFBundleVersion" : "3826.600.41.1.1"
  },
  {
    "source" : "P",
    "arch" : "x86_64",
    "base" : 140703530205184,
    "size" : 291642,
    "uuid" : "6ca6112a-70c8-39a2-8cfa-da2139709d3c",
    "path" : "\/usr\/lib\/system\/libdispatch.dylib",
    "name" : "libdispatch.dylib"
  }
],
  "sharedCache" : {
  "base" : 140703499636736,
  "size" : 30064771072,
  "uuid" : "0ae31967-678a-32d5-85ba-70bd6a05c7c8"
},
  "vmSummary" : "ReadOnly portion of Libraries: Total=1.4G resident=0K(0%) swapped_out_or_unallocated=1.4G(100%)\nWritable regions: Total=4.5G written=0K(0%) resident=0K(0%) swapped_out=0K(0%) unallocated=4.5G(100%)\n\n                                VIRTUAL   REGION \nREGION TYPE                        SIZE    COUNT (non-coalesced) \n===========                     =======  ======= \nAccelerate framework               256K        2 \nActivity Tracing                   256K        1 \nAttributeGraph Data               1024K        1 \nCG image                           148K       21 \nCG raster data                    7440K       15 \nColorSync                          284K       38 \nCoreAnimation                     4916K      183 \nCoreGraphics                        20K        4 \nCoreMedia memory pool               32K        1 \nCoreUI image data                 1248K       20 \nFoundation                         160K        3 \nIOKit                             7940K        1 \nImage IO                          4468K        2 \nKernel Alloc Once                    8K        1 \nMALLOC                             4.3G      202 \nMALLOC guard page                  120K       30 \nSTACK GUARD                       56.1M       35 \nStack                             25.3M       35 \nVM_ALLOCATE                       96.1M     1689 \n__CTF                               824        1 \n__DATA                            37.1M      975 \n__DATA_CONST                     105.8M      991 \n__DATA_DIRTY                      2587K      342 \n__FONT_DATA                        2352        1 \n__INFO_FILTER                         8        1 \n__LINKEDIT                       210.6M       11 \n__OBJC_RO                         61.3M        1 \n__OBJC_RW                         2396K        2 \n__TEXT                             1.2G     1009 \n__TPRO_CONST                         16        2 \nlibnetwork                         640K       16 \nmapped file                      900.7M      351 \nshared memory                     1824K       20 \n===========                     =======  ======= \nTOTAL                              7.0G     6007 \n",
  "legacyInfo" : {
  "threadTriggered" : {
    "queue" : "com.apple.main-thread"
  }
},
  "logWritingSignature" : "711e75ca4eff1914e38b2c3c24f0ff1d2115c738",
  "trialInfo" : {
  "rollouts" : [
    {
      "rolloutId" : "67fd77fe1f9da9148f70d6ed",
      "factorPackIds" : {

      },
      "deploymentId" : 240000020
    },
    {
      "rolloutId" : "645eb1d0417dab722a215927",
      "factorPackIds" : {

      },
      "deploymentId" : 240000005
    }
  ],
  "experiments" : [

  ]
}
}

Model: MacPro7,1, BootROM 9999.999.999.999.999, 12 processors, 12th Gen Intel(R) Core(TM) i7-12700, 2,11 GHz, 64 GB, SMC 
Graphics: AMD Radeon RX 6900 XT, AMD Radeon RX 6900 XT, PCIe, 16 GB
Display: SwitchResX4 - MSI MAG321CQR, 2560 x 1440 (QHD/WQHD - Wide Quad High Definition), Main, MirrorOff, Online
Display: C32JG5x, 2560 x 1440 (QHD/WQHD - Wide Quad High Definition), MirrorOff, Online
Display: VW246, 1920 x 1080 (1080p FHD - Full High Definition), MirrorOff, Online
Bluetooth: Version (null), 0 services, 0 devices, 0 incoming serial ports
Network Service: Ethernet, Ethernet, en0
Network Service: Happ Plus, VPN (su.ffg.happ.plus), utun6
Serial ATA Device: ST20000NM007D-3DJ103, 20 TB
USB Device: USB32Bus
USB Device: ITE Device
USB Device: USB2.0 Hub
USB Device: Rutoken lite
USB Device: USB GAMING MOUSE
USB Device: USB Keyboard
USB Device: USB Advanced Audio Device
USB Device: miscellaneous_device
Thunderbolt Bus: 
