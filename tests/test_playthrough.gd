extends SceneTree
## Drives the real Main scene through title, overlays, 24 plates by legal cell
## marks and hints, undo/restart, both endings, resume and restart chapter.

const Data = preload("res://scripts/data.gd")
const PlateState = preload("res://scripts/plate_state.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("DECK_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://dark_room_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	await _test_new_game_and_controls()
	await _test_stuck_recovery_flow()
	await _test_chapter_completion_and_resume()
	await _test_full_campaign_develop_ending()
	await _test_full_campaign_dark_ending()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _overlay_has_text(fragment: String) -> bool:
	if main.overlay_vbox == null:
		return false
	for child in main.overlay_vbox.get_children():
		if child is Label or child is Button:
			if child.text.contains(fragment):
				return true
	return false


func _solve_current_board_clean() -> void:
	var safety := 0
	var st = main.state
	var num: int = st.current_level_number()
	while not st.level_complete and safety < 120:
		var placed := false
		for flat in range(49):
			var want: int = PlateState.FILLED if int(st.solution[flat]) == 1 else PlateState.MARKED
			if int(st.cells[flat]) != want:
				main._on_cell_pressed(flat)
				placed = true
				safety += 1
				break
		if not placed:
			break
	check(st.level_complete, "plate %d solved by legal cell marks" % num)
	check(st.level_hints == 0 and st.clean_develop and st.score == 100, "plate %d solved clean for 100" % num)
	check(st.lines_done == 14 and st.matches_solution(), "plate %d all lines gold" % num)
	main.complete_delay = 0.0
	if main.overlay_kind != "level_complete":
		main._on_level_completed()
	check(main.overlay_kind == "level_complete", "plate complete overlay shown")
	await process_frame


func _play_chapter_with_choice(choice_id: String) -> void:
	for li in range(4):
		check(main.state.level_index == li and not main.state.level_complete, "plate %d ready" % li)
		await _solve_current_board_clean()
		main._on_complete_next()
		await process_frame
	check(main.overlay_kind == "choice", "choice overlay after chapter")
	check(_overlay_has_text(str(Data.chapter(main.state.chapter_index)["choice"]["left"]["label"])), "develop option shown")
	check(_overlay_has_text(str(Data.chapter(main.state.chapter_index)["choice"]["right"]["label"])), "dark option shown")
	main._on_choice(choice_id)
	check(main.overlay_kind == "chapter_outro", "chapter outro opens")
	check(_overlay_has_text("CHAPTER %s CLOSES" % str(Data.chapter(main.state.chapter_index)["num"])), "outro heading shown")
	main._on_outro_continue()
	await process_frame


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false and main.tray_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE DEVELOPING", "fresh CTA")
	check(_overlay_has_text("The Dark Room"), "title name shown")
	check(_overlay_has_text("The light remembers what the fire took."), "title tagline shown")
	check(_overlay_has_text("24 silver plates"), "title scope shown")
	check(_overlay_has_text("6 chapters"), "title chapter count shown")
	main._on_open_howto()
	check(main.overlay_kind == "howto", "howto opens")
	check(_overlay_has_text("seven-by-seven silver-gelatine glass negative"), "howto explains board")
	check(_overlay_has_text("Tap a cell once to expose it as silver"), "howto explains cell cycle")
	check(_overlay_has_text("exactly one solution"), "howto explains unique solution")
	check(_overlay_has_text("Finish without a hint for a CLEAN DEVELOP"), "howto explains clean develop")
	check(_overlay_has_text("two endings"), "howto explains branching endings")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens")
	check(_overlay_has_text("EDITH MARLOW"), "edith listed")
	check(_overlay_has_text("GIDEON SAYRE"), "gideon listed")
	check(_overlay_has_text("DR. HESTER MUNDEN"), "hester listed")
	check(_overlay_has_text("AURELIAN GORSE"), "aurelian listed")
	check(_overlay_has_text("Not yet met"), "later cast teased as unmet")
	check(_overlay_has_text("Who kept the negative?"), "cast heading shown")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._on_open_settings()
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.backdrop.reduce_motion == true and main.board_view.reduce_motion == true and main.scene_view.reduce_motion == true and main.tray_view.reduce_motion == true, "motion applied to all views")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.backdrop.high_contrast == true and main.board_view.high_contrast == true and main.scene_view.high_contrast == true and main.tray_view.high_contrast == true, "high contrast applied")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound toggled on")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("high_contrast")
	main._on_toggle_setting("large_text")
	check(not main.meta.get_setting("reduce_motion") and not main.meta.get_setting("high_contrast") and not main.meta.get_setting("large_text"), "settings restored")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _test_new_game_and_controls() -> void:
	main._on_title_primary()
	check(main.overlay_kind == "chapter_intro", "new game opens chapter intro")
	check(_overlay_has_text("The Red Lamp"), "chapter I title in intro")
	check(_overlay_has_text("BEGIN THE PLATES"), "chapter intro CTA")
	check(_overlay_has_text("CHAPTER I"), "chapter numeral in intro")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "chapter intro closes into play")
	check(main.board_view.visible and main.tray_view.visible and main.scene_view.visible, "gameplay visible")
	check(main.meta.has_progress(), "progress saved")
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "chapter I plate 1")
	check(main.chapter_label.text == "CHAPTER I · PLATE 1 OF 4", "chapter label")
	check(main.scene_counter_label.text == "PLATE 01 / 24", "counter label")
	check(main.goal_title_label.text == "The Wharf Bell", "plate name label")
	check(main.dialogue_label.text.contains("seven-by-seven field of smoked glass"), "plate story line")
	check(main.speaker_label.text == "THE DARK ROOM", "narrator speaker label")
	# Hint before any press shows exact cell, then undo and restart stay free.
	var want_hint := int(main.state.find_hint()["cell"])
	main._on_hint_pressed()
	check(main.board_view.hint_anchor == want_hint, "hint marks exact cell")
	check(main.board_view.hint_state == int(main.state.cells[want_hint]), "hint carries target state")
	check(main.info_label.text.contains("Hint: row"), "hint text shown")
	check(main.state.hints_used == 1 and main.state.level_hints == 1, "hint counter")
	check(main.state.moves == 1, "hint counts as one placement")
	main._on_undo_pressed()
	await process_frame
	check(main.state.moves == 0 and main.state.history.is_empty(), "undo after hint restores board")
	check(main.state.hints_used == 1, "total hints used is remembered")
	check(main.info_label.text.contains("One mark wound back"), "undo text")
	main._on_undo_pressed()
	check(main.info_label.text.contains("Nothing to undo yet."), "empty undo notice")
	main._on_restart_plate()
	await process_frame
	check(main.state.moves == 0 and main.state.hints_used == 0 and main.state.level_hints == 0 and main.overlay_kind == "", "restart clears plate and hint counters")
	check(main.info_label.text.contains("plate is reset"), "restart text")
	# Three-state cell cycle: UNKNOWN -> FILLED -> MARKED -> UNKNOWN, with clear feedback.
	var zero := -1
	for i in range(49):
		if int(main.state.solution[i]) == 0:
			zero = i
			break
	check(zero >= 0, "zero cell exists")
	main._on_cell_pressed(zero)
	check(int(main.state.cells[zero]) == PlateState.FILLED and main.state.moves == 1, "tap 1 exposes silver")
	check(main.info_label.text.contains("Silver exposed at row"), "expose info shown")
	main._on_cell_pressed(zero)
	check(int(main.state.cells[zero]) == PlateState.MARKED and main.state.moves == 2, "tap 2 scratches cross")
	check(main.info_label.text.contains("Cross scratched at row"), "cross info shown")
	main._on_cell_pressed(zero)
	check(int(main.state.cells[zero]) == PlateState.UNKNOWN and main.state.moves == 3, "tap 3 clears cell")
	check(main.info_label.text.contains("Cleared at row"), "clear info shown")
	main._on_cell_pressed(zero)
	main._on_cell_pressed(zero)
	main._on_cell_pressed(zero)
	check(main.state.moves == 6 and main.board_view.hint_anchor == -1, "hint cleared after taps")
	main._on_restart_plate()
	await process_frame
	check(main.state.moves == 0, "restart after cycle")


func _test_stuck_recovery_flow() -> void:
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	await process_frame
	main._open_overlay("stuck")
	check(main.overlay_kind == "stuck", "stuck overlay opens manually")
	check(_overlay_has_text("THE PLATE WAITS"), "stuck title")
	check(_overlay_has_text("UNDO ONE MARK"), "stuck undo button")
	check(_overlay_has_text("RESTART THIS PLATE"), "stuck restart button")
	check(_overlay_has_text("always free"), "stuck explanation")
	main._on_stuck_undo()
	await process_frame
	check(main.overlay_kind == "" and main.state.moves == 0, "stuck undo works")
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	main._open_overlay("stuck")
	main._on_stuck_restart()
	await process_frame
	check(main.overlay_kind == "" and main.state.moves == 0, "stuck restart works")
	# Menu overlay controls.
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(_overlay_has_text("PAUSED"), "menu title")
	check(_overlay_has_text("RESTART THIS PLATE"), "menu restart plate")
	check(_overlay_has_text("RESTART CHAPTER"), "menu restart chapter")
	main._on_resume()
	check(main.overlay_kind == "", "menu resumes")
	main._on_menu_pressed()
	main._on_menu_settings()
	check(main.overlay_kind == "settings", "menu settings opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings returns to menu")
	main._on_menu_howto()
	check(main.overlay_kind == "howto", "menu howto opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto returns to menu")
	main._on_menu_characters()
	check(main.overlay_kind == "characters", "menu characters opens")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "characters returns to menu")
	main._on_resume()


func _test_chapter_completion_and_resume() -> void:
	for li in range(4):
		await _solve_current_board_clean()
		if li < 3:
			check(_overlay_has_text("PLATE DEVELOPED"), "plate complete heading")
			check(_overlay_has_text("CLEAN DEVELOP"), "clean develop label")
			check(_overlay_has_text("NEXT PLATE"), "next plate button")
			main._on_complete_next()
			await process_frame
		else:
			check(_overlay_has_text("CLEAN DEVELOP"), "fourth plate clean label")
			check(_overlay_has_text("FACE THE CHOICE"), "final plate button")
			main._on_complete_next()
			await process_frame
	check(main.overlay_kind == "choice", "chapter I choice opens")
	check(main.state.chapter_complete, "chapter complete flag")
	check(_overlay_has_text("WHAT WILL YOU DO?"), "choice heading")
	check(_overlay_has_text("UNHOOD THE RED LAMP"), "chapter I develop label")
	check(_overlay_has_text("KEEP THE RED LAMP HOODED"), "chapter I dark label")
	# Resume from pending choice: save then title then continue reopens the choice.
	main.meta.save_progress(main.state)
	main.show_title()
	check(main._title_cta_text() == "CONTINUE CHAPTER I", "continue CTA mid campaign")
	main._on_title_primary()
	check(main.overlay_kind == "choice", "resume reopens pending choice")
	main._on_choice("dark")
	check(main.overlay_kind == "chapter_outro", "chapter I outro opens")
	check(_overlay_has_text("CHAPTER I CLOSES"), "outro heading")
	check(_overlay_has_text("Plates developed 0 times so far · 4 needed for the light ending"), "develop tally in outro")
	main._on_outro_continue()
	check(main.overlay_kind == "chapter_intro", "chapter II intro opens")
	check(_overlay_has_text("The Glass Ward"), "chapter II title in intro")
	main._on_chapter_begin()
	check(main.state.chapter_index == 1 and main.state.level_index == 0, "chapter II plate 1 ready")
	# Restart chapter returns to intro and clears current chapter progress only.
	main._on_cell_pressed(int(main.state.find_hint()["cell"]))
	main._on_menu_pressed()
	main._on_restart_chapter()
	check(main.overlay_kind == "chapter_intro" and main.state.level_index == 0 and main.state.moves == 0, "restart chapter resets plate")
	check(main.state.choices == ["dark"], "earlier chapter choice kept")
	main._on_chapter_begin()


func _test_full_campaign_develop_ending() -> void:
	main.start_new_game()
	check(main.overlay_kind == "chapter_intro" and main.state.chapter_index == 0 and main.state.choices.is_empty(), "new game resets campaign")
	main._on_chapter_begin()
	var picks := ["develop", "develop", "develop", "develop", "dark", "dark"]
	for ci in range(6):
		check(main.state.chapter_index == ci, "campaign chapter %d active" % ci)
		check(main.chapter_title_label.text == str(Data.chapter(ci)["title"]), "chapter %d title in HUD" % ci)
		await _play_chapter_with_choice(picks[ci])
		if ci < 5:
			check(main.overlay_kind == "chapter_intro", "chapter %d intro follows" % (ci + 1))
			check(_overlay_has_text(str(Data.chapter(ci + 1)["title"])), "chapter %d title shown" % (ci + 1))
			main._on_chapter_begin()
	check(main.overlay_kind == "ending", "develop ending overlay opens")
	check(main.state.ending == "develop" and main.state.develop_count() == 4, "develop ending with four develops")
	check(_overlay_has_text("DEVELOP THE LAST PLATE"), "develop ending title shown")
	check(_overlay_has_text("The light remembers what the fire took."), "develop ending subtitle shown")
	check(_overlay_has_text("You developed 4 of 6 plates in the light."), "develop ending tally")
	check(_overlay_has_text("One other reading waits beyond the glass."), "other ending teased")
	check(main.meta.has_ending("develop"), "develop ending recorded in meta")
	main._on_ending_title()
	check(main.screen == "title" and main.overlay_kind == "title", "ending returns to title")
	check(main._title_cta_text() == "BEGIN AGAIN", "CTA after ending says begin again")
	main._on_title_primary()
	check(main.state.chapter_index == 0 and main.state.level_index == 0 and main.state.ending == "" and main.state.choices.is_empty(), "begin again resets story")
	check(main.overlay_kind == "chapter_intro", "begin again opens chapter I intro")
	main._on_chapter_begin()


func _test_full_campaign_dark_ending() -> void:
	for ci in range(6):
		check(main.state.chapter_index == ci, "dark run chapter %d active" % ci)
		await _play_chapter_with_choice("dark")
		if ci < 5:
			check(main.overlay_kind == "chapter_intro", "dark run chapter %d intro" % (ci + 1))
			main._on_chapter_begin()
	check(main.state.ending == "dark" and main.state.develop_count() == 0, "dark ending with zero develops")
	check(_overlay_has_text("SMOTHER THE LAST PLATE"), "dark ending title shown")
	check(_overlay_has_text("Some negatives wait for a slower light."), "dark ending subtitle shown")
	check(_overlay_has_text("You developed 0 of 6 plates in the light."), "dark ending tally")
	check(_overlay_has_text("Both readings discovered."), "both endings acknowledged")
	check(main.meta.has_ending("dark") and main.meta.has_ending("develop"), "both endings in meta")
	main._on_ending_title()
	check(main._title_cta_text() == "BEGIN AGAIN", "title after dark ending")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens at end")
	check(_overlay_has_text("London studio"), "edith bio unlocked for final roster")
	check(_overlay_has_text("Night pressman"), "gideon role unlocked")
	check(not _overlay_has_text("Not yet met"), "no locked cast entries after full campaign")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters closes back to title")
	main.meta._reset_defaults()
	check(main.meta.seen_characters.is_empty() and main.meta.endings_seen.is_empty() and not main.meta.has_progress(), "meta defaults reset")