"""Optional headless Qt test. Requires PySide6-Essentials."""
import os
from pathlib import Path
os.environ.setdefault('QT_QPA_PLATFORM','offscreen')
from PySide6.QtCore import QUrl, QDateTime, QPoint, Qt
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest

app = QGuiApplication([])
view = QQuickView()
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.setInitialProperties(dict(edge=0, russian=True, now=QDateTime.currentDateTime()))
view.setSource(QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1] / '.config/quickshell/alykard/Bar.qml')))
bar = view.rootObject()
assert bar
view.show()
events = []
bar.rotatePanel.connect(lambda: events.append('edge'))
bar.switchLanguage.connect(lambda: events.append('lang'))
bar.launch.connect(lambda: events.append('app'))
for side in range(4):
    for ru in (True, False):
        vertical = side % 2
        w, h = (52, 900) if vertical else (1440, 44)
        view.resize(w,h)
        bar.setProperty('edge', side)
        bar.setProperty('russian', ru)
        QTest.qWait(20)
        assert bar.property('vertical') == bool(vertical)
        events.clear()
        for pos in [QPoint(24,22), QPoint(w-26,h-22), QPoint(w-26,h-60) if vertical else QPoint(w-68,h-22)]:
            QTest.mouseClick(view,Qt.LeftButton,Qt.NoModifier,pos)
        assert events == ['app','edge','lang'], (events,side,ru)
print('OK: 8 states, 24 clicks')
