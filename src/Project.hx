package;

import ceramic.Entity;
import ceramic.InitSettings;

class Project extends Entity {
    function new(settings:InitSettings) {
        super();

        settings.title = "CeramicTracker";
        settings.antialiasing = 2;
        settings.background = Theme.mainBg;
        settings.windowWidth = 1100;
        settings.windowHeight = 700;
        settings.scaling = RESIZE;
        settings.resizable = true;

        app.onceReady(this, ready);

    }

    function ready() {
        app.scenes.main = new TrackerScene();
    }

}
