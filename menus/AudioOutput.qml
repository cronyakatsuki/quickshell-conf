import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs.components

Scope {
  PickerMenu {
    id: picker

    readonly property list<PwNode> outputNodes: {
      const nodes = Pipewire.nodes.values.filter(n => n.isSink && !n.isStream);
      return nodes;
    }

    itemCount: outputNodes.length
    fontSize: 30

    ipcTarget: "audio-output-menu"

    entries: {
      var vals = outputNodes;
      return vals.map(function (e) {
        return {
          label: e.description,
          icon: "audio-speakers",
          payload: e
        };
      });
    }

    onChosen: function (entry) {
      if (entry.payload)
        Pipewire.preferredDefaultAudioSink = entry.payload;
      picker.hide();
    }
  }
}
