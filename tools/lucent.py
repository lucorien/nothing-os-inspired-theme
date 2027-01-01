"""Generate native Kvantum SVG slices and a Dolphin-specific dark palette."""
from xml.etree import ElementTree as ET


def paint(cfg, accent, ink, *, dolphin=False, black=False):
    cfg['%General'] = dict(composite='true', translucent_windows='true', blurring='true',
                           popup_blurring='true', reduce_window_opacity='36',
                           joined_inactive_tabs='false', group_toolbar_buttons='false',
                           scrollbar_width='10', slim_toolbars='false')
    cfg['Hacks'] = dict(transparent_dolphin_view='true', blur_translucent='true')
    cfg['GeneralColors'] = {
        'window.color': '#040507', 'window.text.color': '#f5f5f5',
        'base.color': '#040507', 'alt.base.color': '#111318', 'text.color': '#f5f5f5',
        'button.color': '#16181e', 'button.text.color': '#f5f5f5',
        'highlight.color': accent, 'highlight.text.color': ink, 'highlighted.text.color': ink,
        'inactive.highlight.color': accent, 'inactive.highlight.text.color': ink,
        'inactive.highlighted.text.color': ink,
        'focus.color': accent, 'hover.color': accent, 'link.color': '#78bcff',
        'tooltip.base.color': '#111318', 'tooltip.text.color': '#ffffff'}
    svg = ET.Element('svg', xmlns='http://www.w3.org/2000/svg', width='240', height='576')
    states = ('normal', 'focused', 'pressed', 'toggled', 'disabled')
    clear = 'transparent'
    button = ('#16181e', '#292d35', accent, accent, '#141519')
    hover = '#' + ''.join(f'{round(c * 0.42 + 12):02x}' for c in bytes.fromhex(accent[1:]))
    surfaces = {
        'Window': (0, ['#040507']*5),
        'Toolbar': (0, ['#0c0e12']*5),
        'Tab': (10, (clear, hover, accent, accent, clear)),
        'PanelButtonCommand': (6, button),
        'PanelButtonTool': (6, (clear, '#282b32', accent, accent, clear)),
        'LineEdit': (9, ['#0b0c10']*5),
        'ItemView': (5, (clear, hover, accent, accent, clear)),
        'ScrollbarGroove': (0, [clear]*5),
        'ScrollbarSlider': (4, ('#777982', accent, accent, accent, '#42434a')),
        'Menu': (14, ['#08090d']*5),
        'MenuItem': (7, (clear, accent, accent, accent, clear)),
        'Dock': (0, ['#0c0e12']*5),
    }
    if dolphin:
        # Dolphin uses a separate palette for its file view and toolbar.
        cfg['%General'].update(animate_states='true', attach_active_tab='false',
                               scroll_width='9', splitter_width='5')
        cfg['GeneralColors'].update({'highlight.text.color': '#ffffff',
            'highlighted.text.color': '#ffffff', 'inactive.highlight.text.color': '#ffffff',
            'inactive.highlighted.text.color': '#ffffff', 'highlight.color': hover,
            'inactive.highlight.color': hover})
        ink = '#ffffff'
        surfaces.update({
            'Tab': (9, (clear, accent, accent, accent, clear)),
            'ItemView': (8, (clear, accent, accent, accent, clear)),
            'PanelButtonTool': (10, (clear, accent, accent, accent, clear)),
            'PanelButtonCommand': (9, ('#252933', accent, accent, accent, '#141519')),
            'LineEdit': (11, ('#080a10', '#101c2c', '#101c2c', '#101c2c', '#080a10')),
            'MenuItem': (8, (clear, accent, accent, accent, clear)),
        })
    if black:
        for key in ('window.color', 'base.color', 'alt.base.color'):
            cfg['GeneralColors'][key] = '#000000'
    for row, (section, (r, colors)) in enumerate(surfaces.items()):
        if black and section in ('Menu','Toolbar','Dock','LineEdit'):
            colors = ['#000000'] * 5
        prefix = 'lucent' + section.lower()
        props = {'frame': 'true' if r else 'false', 'frame.element': prefix,
                 'interior': 'true', 'interior.element': prefix,
                 'text.normal.color': '#f5f5f5', 'text.focus.color': '#ffffff',
                 'text.press.color': ink if colors[2] == accent else '#ffffff',
                 'text.toggle.color': ink if colors[3] == accent else '#ffffff',
                 'text.disabled.color': '#9698a0'}
        for side in ('top','bottom','left','right'):
            props['frame.' + side] = str(r)
        if section == 'MenuItem':
            props.update({'text.focus.color': ink, 'text.margin.top': '3',
                          'text.margin.bottom': '3', 'text.margin.left': '6',
                          'text.margin.right': '6'})
        cfg[section] = props
        for col, (state, color) in enumerate(zip(states, colors)):
            group = ET.SubElement(svg, 'g', transform=f'translate({col*48} {row*48})',
                                  fill=color if color != clear else '#000000',
                                  opacity='0' if color == clear else {'Menu':'0.76', 'Toolbar':'0.23', 'Dock':'0.44', 'LineEdit':'0.48'}.get(section,'1'))
            if dolphin and color != clear:
                if section in ('Tab', 'ItemView', 'PanelButtonTool', 'PanelButtonCommand', 'MenuItem'):
                    alpha = {'focused': '0.28', 'pressed': '0.58', 'toggled': '0.47'}
                    if section == 'Tab':
                        alpha.update(focused='0.16', toggled='0.22')
                    group.set('opacity', alpha.get(state, '0.65'))
                elif section in ('Toolbar', 'Dock', 'LineEdit'):
                    group.set('opacity', {'Toolbar':'0.38', 'Dock':'0.54', 'LineEdit':'0.67'}[section])
            if black and section in ('Menu','Toolbar','Dock','LineEdit'):
                group.set('opacity','1')
            base = prefix + '-' + state
            def rect(suffix, x, y, w, h):
                ET.SubElement(group, 'rect', id=base+suffix, x=str(x), y=str(y),
                              width=str(w), height=str(h))
            rect('', r, r, 20, 20)
            if not r:
                continue
            end = r + 20
            rect('-top', r, 0, 20, r)
            rect('-bottom', r, end, 20, r)
            rect('-left', 0, r, r, 20)
            rect('-right', end, r, r, 20)
            for v, y, dy in [('top', r, -1), ('bottom', end, 1)]:
                for h, x, dx in [('left', r, -1), ('right', end, 1)]:
                    path = f'M{x} {y} l{dx*r} 0 A{r} {r} 0 0 {int(dx==dy)} {x} {y+dy*r} Z'
                    ET.SubElement(group, 'path', id=base+'-'+v+h, d=path)
    # Keep each slice self-contained when rendered by element ID.
    for group in svg:
        for child in group:
            child.set('fill', group.get('fill'))
            child.set('fill-opacity', group.get('opacity'))
        del group.attrib['opacity']
    if dolphin:
        # Kvantum stretches this slice horizontally, keeping the underline 2 px high.
        for group in svg:
            for piece in list(group):
                if piece.get('id') != 'lucenttab-toggled-bottom':
                    continue
                group.remove(piece)
                stripe = ET.SubElement(group, 'g', id=piece.attrib.pop('id'))
                stripe.append(piece)
                ET.SubElement(stripe, 'rect', x=piece.get('x'), width=piece.get('width'),
                              y=str(int(piece.get('y')) + int(piece.get('height')) - 2),
                              height='2', fill=accent)
    return ET.tostring(svg, encoding='unicode')
