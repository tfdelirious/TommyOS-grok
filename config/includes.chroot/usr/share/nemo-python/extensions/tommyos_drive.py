# Window titles show "T: Drive" instead of "/", and the path bar is blanked
import gi
gi.require_version('Gtk', '3.0')
from gi.repository import GObject, GLib, Gtk, Nemo

def hide_path_bar(widget):
    if widget.__gtype__.name == 'NemoPathBar':
        widget.set_opacity(0)  # hiding it would bring up the address box instead
        widget.set_sensitive(False)
    elif isinstance(widget, Gtk.Container):
        widget.forall(hide_path_bar)

def tidy():
    for window in Gtk.Window.list_toplevels():
        if window.get_title() == '/':
            window.set_title('T: Drive')
        hide_path_bar(window)
    return True

class TommyDrive(GObject.GObject, Nemo.MenuProvider):
    def __init__(self):
        super().__init__()
        GLib.timeout_add(100, tidy)
