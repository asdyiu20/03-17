extends RefCounted

# The small GitHub package shares the original vertex tracks. Each patch
# contains the new topology and sparse, time-differenced offsets in 0.25 mm.
const HASHES = {
	"actor": "06f1e09988011313c194f4722a739d07a29f881f8b31be1913c7b7c35d960da8",
	"akama": "833b7ccae24016bc28e5c824141cef964aae47517a9cbf06f745b1b79d73d84f",
	"lain": "10fd23e701e99db8454f06dd4cbae02f3e1790bf40bac4e1a148a036b1d9b1cb"
}
static var cache = {}

static func bytes_for(key:String) -> PackedByteArray:
	if cache.has(key):
		return cache[key]
	var base = FileAccess.get_file_as_bytes("res://"+key+".bin")
	if not ProjectSettings.has_setting("autoload/SharedAssets"):
		return base
	var path = OS.get_executable_path().get_base_dir().path_join(key+".patch")
	if not FileAccess.file_exists(path) or FileAccess.get_sha256(path) != HASHES[key]:
		OS.alert("Распакуй папку игры целиком. Нужен файл "+key+".patch версии 0.45.", "03:17")
		return base
	var packed = FileAccess.get_file_as_bytes(path)
	var raw = packed.slice(4).decompress(packed.decode_u32(0),FileAccess.COMPRESSION_DEFLATE)
	var old_width = raw.decode_u32(0)
	var changes = raw.decode_u32(4)
	var height = raw.decode_u32(8)
	var width = raw.decode_u32(12)
	var header = raw.decode_u32(16)
	if base.size()<16 or base.decode_u32(8)!=old_width or base.decode_u32(12)!=height:
		OS.alert("Неверная версия Assets.pck. Распакуй папку игры целиком.", "03:17")
		return base
	var offset = 20 + header
	var result = raw.slice(20,offset)
	var ids = raw.slice(offset,offset+4*changes).to_int32_array()
	offset += changes*4
	var origin = base.size()-old_width*height*12
	var sums = PackedInt32Array()
	sums.resize(changes*3)
	for frame in height:
		var first = origin + frame*old_width*12
		var row = base.slice(first,first+old_width*12).to_float32_array()
		row.resize(width*3)
		for i in changes:
			var ix = ids[i]*3
			var j = i*3
			sums[j] += raw.decode_s16(offset)
			sums[j+1] += raw.decode_s16(offset+2)
			sums[j+2] += raw.decode_s16(offset+4)
			row[ix] += sums[j]*0.00025
			row[ix+1] += sums[j+1]*0.00025
			row[ix+2] += sums[j+2]*0.00025
			offset += 6
		result.append_array(row.to_byte_array())
	cache[key] = result
	return result
