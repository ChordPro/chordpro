// swing.js - module to set a swing feel
//
// Copyright (C) 2025-2026 Jean-François Moine
//
// This file is part of abc2svg.
//
// abc2svg is free software: you can redistribute it and/or modify
// it under the terms of the GNU Lesser General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// abc2svg is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU Lesser General Public License for more details.
//
// You should have received a copy of the GNU Lesser General Public License
// along with abc2svg.  If not, see <http://www.gnu.org/licenses/>.
//
// This module is loaded when "%%playswing" appears in a ABC source.
//
// Parameters
//	%%playswing duration_1 restart_time duration_2
// with the durations and time in percent of the duration of the two notes.
//
// This command may appear globally or in a voice.

"use strict"
if (typeof abc2svg == "undefined")
    var	abc2svg = {}

abc2svg.swing = {
// this function is called from sndgen
    swing: function(first, voice_tb, cfmt) {
    var	v, p_v, sw, s, s2, d, m, beat, anac, cmp,
	C = abc2svg.C,
	nv = voice_tb.length

	// set the times of the notes subject to swing adjustment
	function set_dur(s) {
		cmp = 0
		if (!s.a_meter[0] || s.a_meter[0].top[0] == 'C'
		 || !s.a_meter[0].bot)
			beat = C.BLEN / 4		// quarter note
		else if (s.a_meter[0].bot[0] == 8
		      && s.a_meter[0].top[0] % 3 == 0)
			beat = C.BLEN / 8 * 3,
			cmp = 1
		else
			beat = C.BLEN / s.a_meter[0].bot[0] |0

		// check if there is an anacrusis
		anac = s.time || 0			// resynchronize
		if (!s.time) {
		    var	wm = s.wmeasure
			while (s && s.time < wm) {
				if (s.bar_type) {
					anac = wm - s.time
					break
				}
				s = s.next
			} 
		}
	} // set_dur()

	function duradj(s, d) {
		s.dur += d
		for (m = 0; m < s.nhd; m++)
			s.notes[m].dur += d
	} // dur_adj()

	function timadj(s, s2, tim) {
		while (s != s2) {
			s = s.next
			s.time = tim
		}
		return s
	} // timadj()

	for (v = 0; v < nv; v++) {
		p_v = voice_tb[v]
		sw = cfmt.swing || p_v.swing
		if (!sw || !p_v.sym)
			continue
		set_dur(p_v.meter)
		for (s = p_v.sym; s.next; s = s.next) {
			if (s.subtype == "swing")
				sw = s.sw
			if (!sw
			 || !s.dur) {
				if (s.a_meter)
					set_dur(s)
				continue
			}

			// the first note/rest must
			// start on the beat ..
			// .. or end on the beat plus a 8th note
			// and be equal to or bigger than a 8th note
			if (((s.time + anac) % beat != 0
			  && (s.time + anac + s.dur) % beat != 192) // 192 = 8th note
			 || s.dur < 192
			 || s.dur == beat)
				continue

			for (s2 = s.next; s2; s2 = s2.next) {
				if (s2.dur)
					break
			}
			if (!s2)
				break

			// (assume s.dur always multiple of 192 - 8th)
			// (3.84 i a quarter note / 100
			if (!cmp) {				// simple meter
				duradj(s, 3.84 * (sw[0] - 50))
				s = timadj(s, s2, s.time + s.dur + 3.84 * sw[1])
				duradj(s, 3.84 * (sw[2] - 50))
			} else if (s2.dur == 192) {		// compound c/c
				duradj(s, 3.84 * (sw[0] - 50))
				s = timadj(s, s2, s.time + s.dur + 3.84 * sw[1])
				duradj(s, 3.84 * (sw[2] + sw[3] + sw[4] - 100))
			} else if (s.dur == 384) {		// compound cc/
				duradj(s, 3.84 * (sw[0] + sw[1] + sw[2] - 100))
				s = timadj(s, s2, s.time + s.dur + 3.84 * sw[3])
				duradj(s, 3.84 * (sw[4] - 50))
			} else {				// compound 3 notes
				duradj(s, 3.84 * (sw[0] - 50))
				s = timadj(s, s2, s.time + s.dur + 3.84 * sw[1])
				duradj(s, 3.84 * (sw[2] - 50))
				for (s2 = s.next; s2; s2 = s2.next) {
					if (s2.dur)
						break
				}
				if (!s2)
					break
				s = timadj(s, s2, s.time + s.dur + 3.84 * sw[3])
				duradj(s, 3.84 * (sw[4] - 50))
			}
			if (s.dur > beat / (cmp ? 1 : 2))
				s = s.prev
		}
	}
    }, // swing()

    set_fmt: function(of, cmd, parm) {
    var	parse, sw, curvoice, i, s,
	t = 0

	function bad() {
		abc.syntax(1, "%%playswing %note [ %silence %note ] *")
	}

	if (cmd == "playswing") {
		parse = this.get_parse(),
		curvoice = this.get_curvoice()
		sw = /(\d+)\s*(\d*)\s*(\d*)\s*(\d*)\s*(\d*)/.exec(parm)

		if (sw) {
			sw = sw.splice(1)
			for (i = 0; i < sw.length; i++) {
				sw[i] = +sw[i]
				t += sw[i]
			}
			if (!sw[0] || t > 150)
				return bad()
			if (!sw[2])
				sw[2] = 100 - sw[0] - sw[1]
			if (!sw[4])
				sw[4] = 150 - sw[0] - sw[1] - sw[2] - sw[3]
		}
		if (parse.state >= 2) {
			s = this.new_block("swing", 1)
			s.sw = sw
			if (sw)
				curvoice.swing = 1 //true
		} else {
			this.cfmt().swing = sw
		}
		return
	}
	of(cmd, parm)
    }, // set_fmt()

    set_hooks: function(abc) {
	abc.set_format = abc2svg.swing.set_fmt.bind(abc, abc.set_format)
    }
} // swing

if (!abc2svg.mhooks)
	abc2svg.mhooks = {}
abc2svg.mhooks.swing = abc2svg.swing.set_hooks
