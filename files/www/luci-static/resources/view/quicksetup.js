'use strict';
'require view';
'require form';
'require uci';
'require rpc';
'require ui';

var callApplyVlan = rpc.declare({
	object: 'quicksetup',
	method: 'apply_vlan',
	params: ['vid'],
	expect: { result: '' }
});

var callGetVlan = rpc.declare({
	object: 'quicksetup',
	method: 'get_vlan',
	expect: { vid: '' }
});

var callTxPowerList = rpc.declare({
	object: 'iwinfo',
	method: 'txpowerlist',
	params: ['device'],
	expect: { results: [] }
});

function detectRadios() {
	var r2g = 'radio0';
	var r5g = 'radio1';
	uci.sections('wireless', 'wifi-device', function(s) {
		var name = s['.name'];
		var band = s.band || '';
		var hwmode = s.hwmode || '';
		var ch = parseInt(s.channel, 10);
		if (band === '5g' || hwmode === '11a' || (!isNaN(ch) && ch > 14)) {
			r5g = name;
		} else if (band === '2g' || hwmode === '11g' || hwmode === '11b' || (!isNaN(ch) && ch >= 1 && ch <= 14)) {
			r2g = name;
		}
	});
	return { r2g: r2g, r5g: r5g };
}

function findIfaceForRadio(radioName) {
	var found = null;
	uci.sections('wireless', 'wifi-iface', function(s) {
		if (!found && s.device === radioName) {
			found = s['.name'];
		}
	});
	return found;
}

return view.extend({
	load: function() {
		return Promise.all([
			uci.load('network'),
			uci.load('wireless'),
			callGetVlan().catch(function() { return { vid: '' }; })
		]).then(function(res) {
			var radios = detectRadios();
			return Promise.all([
				Promise.resolve(res[0]),
				Promise.resolve(res[1]),
				Promise.resolve(res[2]),
				callTxPowerList(radios.r2g).catch(function() { return []; }),
				callTxPowerList(radios.r5g).catch(function() { return []; })
			]);
		});
	},

	render: function(data) {
		var currentVid = (data[2] && data[2].vid) ? String(data[2].vid) : '';
		var txList2g = Array.isArray(data[3]) ? data[3] : [];
		var txList5g = Array.isArray(data[4]) ? data[4] : [];
		var vlanExpanded = (currentVid !== '');

		var radios = detectRadios();
		var iface2g = findIfaceForRadio(radios.r2g);
		var iface5g = findIfaceForRadio(radios.r5g);

		var m = new form.Map('network', _('Quick Setup'),
			_('Configure IPv4 address, 2.4GHz / 5GHz wireless settings, and optional VLAN bridging.'));

		/* 1. IPv4 Only */
		var sLan = m.section(form.NamedSection, 'lan', 'interface', _('IPv4 Settings'));
		sLan.anonymous = true;
		sLan.addremove = false;

		var oIp = sLan.option(form.Value, 'ipaddr', _('IPv4 Address'));
		oIp.datatype = 'ip4addr';
		oIp.rmempty = false;

		/* Helper to add Mode, ESSID, Channel, Width, Maximum transmit power */
		function buildBandOptions(sectionObj, radioName, ifaceName, is5g, txList) {
			/* Mode */
			var oMode = sectionObj.option(form.ListValue, '_mode_' + radioName, _('Mode'));
			oMode.value('ap', _('Access Point'));
			oMode.value('ap_wds', _('Access Point (WDS)'));
			oMode.value('sta', _('Client'));
			oMode.value('sta_wds', _('Client (WDS)'));
			oMode.cfgvalue = function() {
				if (!ifaceName) return is5g ? 'ap_wds' : 'ap';
				var mode = uci.get('wireless', ifaceName, 'mode') || 'ap';
				var wds = uci.get('wireless', ifaceName, 'wds');
				if (mode === 'ap' && wds === '1') return 'ap_wds';
				if (mode === 'sta' && wds === '1') return 'sta_wds';
				return mode;
			};
			oMode.write = function(sid, val) {
				if (!ifaceName) return;
				if (val === 'ap_wds') {
					uci.set('wireless', ifaceName, 'mode', 'ap');
					uci.set('wireless', ifaceName, 'wds', '1');
				} else if (val === 'sta_wds') {
					uci.set('wireless', ifaceName, 'mode', 'sta');
					uci.set('wireless', ifaceName, 'wds', '1');
				} else {
					uci.set('wireless', ifaceName, 'mode', val);
					uci.set('wireless', ifaceName, 'wds', '0');
				}
			};

			/* ESSID */
			var oSsid = sectionObj.option(form.Value, '_ssid_' + radioName, _('ESSID'));
			oSsid.rmempty = false;
			oSsid.cfgvalue = function() {
				return ifaceName ? (uci.get('wireless', ifaceName, 'ssid') || '') : '';
			};
			oSsid.write = function(sid, val) {
				if (ifaceName)
					uci.set('wireless', ifaceName, 'ssid', val);
			};

			/* Channel */
			var oChan = sectionObj.option(form.ListValue, '_chan_' + radioName, _('Channel'));
			oChan.value('auto', _('Auto'));
			if (!is5g) {
				var ch2g = [
					['1', '1 (2412 MHz)'], ['2', '2 (2417 MHz)'], ['3', '3 (2422 MHz)'],
					['4', '4 (2427 MHz)'], ['5', '5 (2432 MHz)'], ['6', '6 (2437 MHz)'],
					['7', '7 (2442 MHz)'], ['8', '8 (2447 MHz)'], ['9', '9 (2452 MHz)'],
					['10', '10 (2457 MHz)'], ['11', '11 (2462 MHz)'], ['12', '12 (2467 MHz)'],
					['13', '13 (2472 MHz)']
				];
				ch2g.forEach(function(item) { oChan.value(item[0], item[1]); });
			} else {
				var ch5g = [
					['36', '36 (5180 MHz)'], ['40', '40 (5200 MHz)'], ['44', '44 (5220 MHz)'],
					['48', '48 (5240 MHz)'], ['52', '52 (5260 MHz)'], ['56', '56 (5280 MHz)'],
					['60', '60 (5300 MHz)'], ['64', '64 (5320 MHz)'], ['100', '100 (5500 MHz)'],
					['104', '104 (5520 MHz)'], ['108', '108 (5540 MHz)'], ['112', '112 (5560 MHz)'],
					['116', '116 (5580 MHz)'], ['120', '120 (5600 MHz)'], ['124', '124 (5620 MHz)'],
					['128', '128 (5640 MHz)'], ['132', '132 (5660 MHz)'], ['136', '136 (5680 MHz)'],
					['140', '140 (5700 MHz)'], ['149', '149 (5745 MHz)'], ['153', '153 (5765 MHz)'],
					['157', '157 (5785 MHz)'], ['161', '161 (5805 MHz)'], ['165', '165 (5825 MHz)']
				];
				ch5g.forEach(function(item) { oChan.value(item[0], item[1]); });
			}
			oChan.cfgvalue = function() {
				return uci.get('wireless', radioName, 'channel') || (is5g ? '36' : '6');
			};
			oChan.write = function(sid, val) {
				uci.set('wireless', radioName, 'channel', val);
			};

			/* Width */
			var oWidth = sectionObj.option(form.ListValue, '_width_' + radioName, _('Width'));
			if (!is5g) {
				oWidth.value('HT20', '20MHz');
				oWidth.value('HT40', '40MHz');
			} else {
				oWidth.value('VHT20', '20MHz');
				oWidth.value('VHT40', '40MHz');
				oWidth.value('VHT80', '80MHz');
			}
			oWidth.cfgvalue = function() {
				return uci.get('wireless', radioName, 'htmode') || (is5g ? 'VHT40' : 'HT20');
			};
			oWidth.write = function(sid, val) {
				uci.set('wireless', radioName, 'htmode', val);
			};

			/* Maximum transmit power */
			var oTx = sectionObj.option(form.ListValue, '_txpower_' + radioName, _('Maximum transmit power'));
			oTx.value('auto', _('driver default (Max)'));
			if (txList && txList.length > 0) {
				txList.forEach(function(entry) {
					if (entry && entry.dbm !== undefined) {
						oTx.value(String(entry.dbm), String(entry.dbm) + ' dBm (' + entry.mw + ' mW)');
					}
				});
			} else {
				for (var dbm = 30; dbm >= 0; dbm--) {
					oTx.value(String(dbm), String(dbm) + ' dBm');
				}
			}
			oTx.cfgvalue = function() {
				return uci.get('wireless', radioName, 'txpower') || 'auto';
			};
			oTx.write = function(sid, val) {
				if (val === 'auto' || val === '') {
					uci.unset('wireless', radioName, 'txpower');
				} else {
					uci.set('wireless', radioName, 'txpower', val);
				}
			};
		}

		/* 2. 2.4GHz Settings */
		var s2g = m.section(form.NamedSection, 'lan', 'interface', _('2.4GHz Settings'));
		s2g.anonymous = true;
		s2g.addremove = false;
		buildBandOptions(s2g, radios.r2g, iface2g, false, txList2g);

		/* 3. 5GHz Settings */
		var s5g = m.section(form.NamedSection, 'lan', 'interface', _('5GHz Settings'));
		s5g.anonymous = true;
		s5g.addremove = false;
		buildBandOptions(s5g, radios.r5g, iface5g, true, txList5g);

		/* 4. Add VLAN Section right above native LuCI footer buttons */
		var vlanInput = E('input', {
			'type': 'number',
			'id': 'wrtmax-vlan-id',
			'class': 'cbi-input-text',
			'min': '1',
			'max': '4094',
			'placeholder': '1 - 4094',
			'value': currentVid
		});

		var vlanFieldRow = E('div', {
			'class': 'cbi-value',
			'style': vlanExpanded ? 'margin-top: 12px;' : 'display: none; margin-top: 12px;'
		}, [
			E('label', { 'class': 'cbi-value-title', 'for': 'wrtmax-vlan-id' }, _('VLAN ID')),
			E('div', { 'class': 'cbi-value-field' }, [ vlanInput ])
		]);

		var addVlanBtn = E('button', {
			'type': 'button',
			'class': 'btn cbi-button cbi-button-add',
			'click': function(ev) {
				ev.preventDefault();
				vlanExpanded = true;
				vlanFieldRow.style.display = '';
				vlanInput.focus();
			}
		}, _('Add VLAN'));

		var vlanSectionEl = E('div', { 'class': 'cbi-section' }, [
			E('h3', {}, _('VLAN Configuration')),
			E('div', { 'class': 'cbi-section-node' }, [
				E('div', { 'class': 'cbi-value' }, [
					E('label', { 'class': 'cbi-value-title' }, _('VLAN')),
					E('div', { 'class': 'cbi-value-field' }, [ addVlanBtn ])
				]),
				vlanFieldRow
			])
		]);

		this._map = m;
		this._vlanInput = vlanInput;
		this._vlanFieldRow = vlanFieldRow;
		this._currentVid = currentVid;

		return m.render().then(function(mapEl) {
			mapEl.appendChild(vlanSectionEl);
			return mapEl;
		});
	},

	handleSave: function(ev) {
		var m = this._map;
		var vlanInput = this._vlanInput;
		var vidVal = (vlanInput && vlanInput.value) ? vlanInput.value.trim() : '';

		if (vidVal !== '') {
			var num = parseInt(vidVal, 10);
			if (isNaN(num) || num < 1 || num > 4094) {
				ui.addNotification(null, E('p', _('VLAN ID must be between 1 and 4094.')), 'error');
				return Promise.reject(new Error('Invalid VLAN ID'));
			}
		}

		return m.save().then(function() {
			return uci.save();
		}).then(function() {
			if (vidVal !== '') {
				return callApplyVlan(vidVal);
			}
		});
	},

	handleSaveApply: function(ev, mode) {
		return this.handleSave(ev).then(function() {
			ui.changes.apply(mode == '0');
		});
	},

	handleReset: function(ev) {
		if (this._vlanInput) {
			this._vlanInput.value = this._currentVid || '';
			if (!this._currentVid && this._vlanFieldRow) {
				this._vlanFieldRow.style.display = 'none';
			}
		}
		return this._map.reset();
	}
});
