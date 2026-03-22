package;

import ceramic.Sound;

enum ParamType {
    INT;
    FLOAT;
    BOOL;
    ENUM(values:Array<String>);
}

typedef GeneratorParam = {
    name:String,
    type:ParamType,
    min:Float,
    max:Float,
    defaultValue:Float
}

typedef GeneratorDef = {
    id:String,
    name:String,
    params:Array<GeneratorParam>,
    createParams:Void->Dynamic,
    generate:Dynamic->Sound
}

class SoundGenerator {
    static var generators:Map<String, GeneratorDef> = new Map();

    public static function register(def:GeneratorDef):Void {
        generators.set(def.id, def);
    }

    public static function get(id:String):GeneratorDef {
        return generators.get(id);
    }

    public static function all():Array<GeneratorDef> {
        var result:Array<GeneratorDef> = [];
        for (def in generators) {
            result.push(def);
        }
        return result;
    }
}
