# Writes a main that runs every `func test…()` of every XCTestCase subclass in the given files.
import re, sys
calls = []
for path in sys.argv[1:]:
    cls = None
    for line in open(path):
        m = re.match(r'\s*(?:final\s+)?class\s+(\w+)\s*:\s*XCTestCase', line)
        if m: cls = m.group(1); continue
        m = re.match(r'\s*func\s+(test\w+)\s*\(\s*\)\s*(throws)?', line)
        if m and cls:
            calls.append((cls, m.group(1)))
print("import Foundation\n@main enum ShimMain {\n    static func main() {\n        var ran = 0, failed = 0")
for cls, name in calls:
    print(f'        ran += 1; if !shimRun("{cls}.{name}", {{ let t = {cls}(); t.setUp(); defer {{ t.tearDown() }}; try t.{name}() }}) {{ failed += 1 }}')
print('        shimFailures.forEach { print("  \\($0)") }\n        print("Executed \\(ran) tests, \\(failed) failed")\n        exit(failed == 0 ? 0 : 1)\n    }\n}')
