/**
 * ALCARAVAN — Panel Visor de Auditoria y Trazabilidad SGB
 */
(function defineAuditoriaModule(global) {
    "use strict";

    let _container = null;
    let _page = 1;
    const _pageSize = 50;
    let _filters = { modulo: 'todos', search: '', desde: '', hasta: '' };

    function escapeHtml(val) {
        return String(val === undefined || val === null ? '' : val)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function formatearFecha(iso) {
        if (!iso) return '---';
        try {
            return new Date(iso).toLocaleString('es-VE', {
                day: '2-digit', month: '2-digit', year: 'numeric',
                hour: '2-digit', minute: '2-digit', second: '2-digit'
            });
        } catch (_e) {
            return String(iso);
        }
    }

    function badgeModulo(modulo) {
        const map = {
            patentes: 'bg-indigo-500/15 text-indigo-300 border-indigo-500/30',
            vehiculos: 'bg-sky-500/15 text-sky-300 border-sky-500/30',
            contribuyentes: 'bg-emerald-500/15 text-emerald-300 border-emerald-500/30',
            caja: 'bg-amber-500/15 text-amber-300 border-amber-500/30',
            declaraciones: 'bg-purple-500/15 text-purple-300 border-purple-500/30',
            solvencias: 'bg-teal-500/15 text-teal-300 border-teal-500/30',
            usuarios: 'bg-rose-500/15 text-rose-300 border-rose-500/30',
            portal: 'bg-slate-700/60 text-slate-200 border-slate-600'
        };
        return map[modulo] || 'bg-slate-800 text-slate-300 border-slate-700';
    }

    function badgeAccion(accion) {
        const a = String(accion || '').toLowerCase();
        if (a.includes('revocar') || a.includes('eliminar') || a.includes('rechazar') || a.includes('bloquear')) {
            return 'bg-rose-500/15 text-rose-400 border-rose-500/30';
        }
        if (a.includes('reactivar') || a.includes('crear') || a.includes('emitir') || a.includes('verificar') || a.includes('aprobar')) {
            return 'bg-emerald-500/15 text-emerald-400 border-emerald-500/30';
        }
        return 'bg-amber-500/15 text-amber-300 border-amber-500/30';
    }

    function resumenDetalles(item) {
        const d = item.detalles || {};
        const partes = [];
        if (d.numero_patente) partes.push('Patente: ' + d.numero_patente);
        if (d.placa) partes.push('Placa: ' + d.placa);
        if (d.numero_recibo) partes.push('Recibo: ' + d.numero_recibo);
        if (d.numero_solvencia) partes.push('Solvencia: ' + d.numero_solvencia);
        if (d.rif) partes.push('RIF: ' + d.rif);
        if (d.razon_social) partes.push(d.razon_social);
        if (d.codigo_locat) partes.push('LOCAT: ' + d.codigo_locat);
        if (d.estado_anterior && d.estado_nuevo) partes.push(d.estado_anterior + ' -> ' + d.estado_nuevo);
        else if (d.estado_nuevo) partes.push('Estado: ' + d.estado_nuevo);
        if (d.monto_bs != null) partes.push('Bs. ' + Number(d.monto_bs).toLocaleString('es-VE', { minimumFractionDigits: 2 }));
        if (d.motivo) partes.push('Motivo: ' + d.motivo);
        if (d.descripcion) partes.push(d.descripcion);
        return partes.length > 0 ? partes.join(' | ') : (item.entidad_id ? 'ID: ' + item.entidad_id : 'Sin detalles adicionales');
    }

    const Auditoria = {
        render: function(container) {
            _container = container;
            const store = global.HaciendaStore;
            const eventos = (store ? store.get('hacienda_auditoria') : [])
                .slice()
                .sort((a, b) => new Date(b.created_at || 0) - new Date(a.created_at || 0));

            const filtrados = eventos.filter(item => {
                if (_filters.modulo !== 'todos' && String(item.modulo || '').toLowerCase() !== _filters.modulo) return false;
                if (_filters.desde || _filters.hasta) {
                    const f = item.created_at ? String(item.created_at).split('T')[0] : '';
                    if (_filters.desde && f < _filters.desde) return false;
                    if (_filters.hasta && f > _filters.hasta) return false;
                }
                if (_filters.search) {
                    const q = _filters.search.toLowerCase();
                    const blob = [
                        item.usuario_nombre, item.usuario_email, item.usuario_rol,
                        item.modulo, item.accion, item.entidad, item.entidad_id,
                        JSON.stringify(item.detalles || {})
                    ].join(' ').toLowerCase();
                    if (!blob.includes(q)) return false;
                }
                return true;
            });

            const totalPages = Math.max(1, Math.ceil(filtrados.length / _pageSize));
            if (_page > totalPages) _page = totalPages;
            const start = (_page - 1) * _pageSize;
            const pagina = filtrados.slice(start, start + _pageSize);

            container.innerHTML = `
                <div class="space-y-6">
                    <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
                        <div>
                            <h2 class="text-lg font-extrabold text-slate-100 tracking-tight">Bitácora de Auditoría y Trazabilidad</h2>
                            <p class="text-xs text-slate-400">Registro histórico inmutable de operaciones por funcionario, módulo y fecha.</p>
                        </div>
                        <div class="flex items-center gap-2">
                            <span class="px-3 py-1.5 rounded-xl bg-slate-900 border border-slate-800 text-xs font-mono text-slate-300">
                                ${filtrados.length} evento${filtrados.length === 1 ? '' : 's'}
                            </span>
                            <button onclick="window.AuditoriaModule.refrescar()" class="px-3.5 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-bold border border-slate-700 transition flex items-center gap-2">
                                <i class="fas fa-rotate"></i> Sincronizar
                            </button>
                        </div>
                    </div>

                    <div class="bg-slate-900/60 border border-slate-800 rounded-2xl p-4 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-3">
                        <select id="aud-flt-modulo" onchange="window.AuditoriaModule.aplicarFiltros()" class="bg-slate-950 border border-slate-800 rounded-xl px-3 py-2 text-xs text-slate-200 outline-none focus:border-indigo-500">
                            <option value="todos" ${_filters.modulo === 'todos' ? 'selected' : ''}>Todos los módulos</option>
                            <option value="patentes" ${_filters.modulo === 'patentes' ? 'selected' : ''}>Patentes Comerciales</option>
                            <option value="vehiculos" ${_filters.modulo === 'vehiculos' ? 'selected' : ''}>Vehículos</option>
                            <option value="contribuyentes" ${_filters.modulo === 'contribuyentes' ? 'selected' : ''}>Contribuyentes</option>
                            <option value="caja" ${_filters.modulo === 'caja' ? 'selected' : ''}>Taquilla / Pagos</option>
                            <option value="solvencias" ${_filters.modulo === 'solvencias' ? 'selected' : ''}>Solvencias</option>
                            <option value="usuarios" ${_filters.modulo === 'usuarios' ? 'selected' : ''}>Usuarios ACL</option>
                            <option value="portal" ${_filters.modulo === 'portal' ? 'selected' : ''}>Portal Público</option>
                        </select>
                        <input id="aud-flt-desde" type="date" value="${escapeHtml(_filters.desde)}" onchange="window.AuditoriaModule.aplicarFiltros()" class="bg-slate-950 border border-slate-800 rounded-xl px-3 py-2 text-xs text-slate-200 outline-none focus:border-indigo-500" title="Desde">
                        <input id="aud-flt-hasta" type="date" value="${escapeHtml(_filters.hasta)}" onchange="window.AuditoriaModule.aplicarFiltros()" class="bg-slate-950 border border-slate-800 rounded-xl px-3 py-2 text-xs text-slate-200 outline-none focus:border-indigo-500" title="Hasta">
                        <input id="aud-flt-search" type="text" value="${escapeHtml(_filters.search)}" onkeyup="if(event.key==='Enter') window.AuditoriaModule.aplicarFiltros()" placeholder="Buscar funcionario, RIF, patente..." class="bg-slate-950 border border-slate-800 rounded-xl px-3 py-2 text-xs text-slate-200 outline-none focus:border-indigo-500">
                        <div class="flex gap-2">
                            <button onclick="window.AuditoriaModule.aplicarFiltros()" class="flex-1 px-3 py-2 bg-indigo-600 hover:bg-indigo-500 text-white text-xs font-bold rounded-xl transition">Filtrar</button>
                            <button onclick="window.AuditoriaModule.limpiarFiltros()" class="px-3 py-2 bg-slate-800 hover:bg-slate-700 text-slate-300 text-xs font-bold rounded-xl transition">Limpiar</button>
                        </div>
                    </div>

                    <div class="bg-slate-900/60 border border-slate-800 rounded-2xl overflow-hidden shadow-xl">
                        <div class="overflow-x-auto">
                            <table class="w-full text-left border-collapse text-xs">
                                <thead>
                                    <tr class="bg-slate-950/70 border-b border-slate-800 text-[10px] font-bold uppercase tracking-wider text-slate-400">
                                        <th class="py-3 px-4">Fecha / Hora</th>
                                        <th class="py-3 px-4">Usuario / Funcionario</th>
                                        <th class="py-3 px-4">Módulo</th>
                                        <th class="py-3 px-4">Acción</th>
                                        <th class="py-3 px-4">Detalle Operativo</th>
                                        <th class="py-3 px-4 text-right">JSON</th>
                                    </tr>
                                </thead>
                                <tbody class="divide-y divide-slate-800/70">
                                    ${pagina.length === 0 ? `
                                        <tr><td colspan="6" class="py-10 text-center text-slate-500 italic">No hay eventos registrados para los filtros seleccionados.</td></tr>
                                    ` : pagina.map(item => `
                                        <tr class="hover:bg-slate-800/40 transition">
                                            <td class="py-3 px-4 font-mono text-[11px] text-slate-400 whitespace-nowrap">${escapeHtml(formatearFecha(item.created_at))}</td>
                                            <td class="py-3 px-4">
                                                <div class="font-bold text-slate-200">${escapeHtml(item.usuario_nombre || 'Sistema')}</div>
                                                <div class="text-[10px] text-slate-500 font-mono">${escapeHtml(item.usuario_rol || '')}${item.usuario_email ? ' · ' + escapeHtml(item.usuario_email) : ''}</div>
                                            </td>
                                            <td class="py-3 px-4">
                                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold border ${badgeModulo(item.modulo)}">${escapeHtml((item.modulo || '').toUpperCase())}</span>
                                            </td>
                                            <td class="py-3 px-4">
                                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold border ${badgeAccion(item.accion)}">${escapeHtml((item.accion || '').toUpperCase())}</span>
                                            </td>
                                            <td class="py-3 px-4 text-slate-300 max-w-md">${escapeHtml(resumenDetalles(item))}</td>
                                            <td class="py-3 px-4 text-right">
                                                <button onclick="window.AuditoriaModule.verDetalle('${escapeHtml(item.id)}')" class="px-2.5 py-1 bg-slate-800 hover:bg-slate-700 text-slate-300 rounded-lg text-[11px] font-semibold transition">Ver</button>
                                            </td>
                                        </tr>
                                    `).join('')}
                                </tbody>
                            </table>
                        </div>

                        ${totalPages > 1 ? `
                            <div class="px-4 py-3 border-t border-slate-800 flex items-center justify-between text-xs text-slate-400">
                                <span>Página ${_page} de ${totalPages}</span>
                                <div class="flex gap-2">
                                    <button onclick="window.AuditoriaModule.cambiarPagina(${_page - 1})" ${_page <= 1 ? 'disabled' : ''} class="px-3 py-1 rounded-lg bg-slate-800 text-slate-200 disabled:opacity-40">Anterior</button>
                                    <button onclick="window.AuditoriaModule.cambiarPagina(${_page + 1})" ${_page >= totalPages ? 'disabled' : ''} class="px-3 py-1 rounded-lg bg-slate-800 text-slate-200 disabled:opacity-40">Siguiente</button>
                                </div>
                            </div>
                        ` : ''}
                    </div>
                </div>
            `;
        },

        aplicarFiltros: function() {
            _filters.modulo = document.getElementById('aud-flt-modulo')?.value || 'todos';
            _filters.desde = document.getElementById('aud-flt-desde')?.value || '';
            _filters.hasta = document.getElementById('aud-flt-hasta')?.value || '';
            _filters.search = (document.getElementById('aud-flt-search')?.value || '').trim();
            _page = 1;
            if (_container) this.render(_container);
        },

        limpiarFiltros: function() {
            _filters = { modulo: 'todos', search: '', desde: '', hasta: '' };
            _page = 1;
            if (_container) this.render(_container);
        },

        cambiarPagina: function(p) {
            _page = Math.max(1, p);
            if (_container) this.render(_container);
        },

        refrescar: async function() {
            if (global.HaciendaStore && typeof global.HaciendaStore.downloadFreshFromSupabase === 'function') {
                await global.HaciendaStore.downloadFreshFromSupabase('hacienda_auditoria');
            }
            if (_container) this.render(_container);
        },

        verDetalle: function(id) {
            const store = global.HaciendaStore;
            const list = store ? store.get('hacienda_auditoria') : [];
            const item = list.find(e => String(e.id) === String(id));
            if (!item || typeof Swal === 'undefined') return;
            Swal.fire({
                title: `${(item.modulo || '').toUpperCase()} · ${(item.accion || '').toUpperCase()}`,
                html: `<pre class="text-left text-[11px] font-mono bg-slate-950 text-emerald-300 p-3 rounded-xl overflow-auto max-h-80 border border-slate-800">${escapeHtml(JSON.stringify(item, null, 2))}</pre>`,
                width: 640,
                confirmButtonColor: '#4f46e5'
            });
        }
    };

    global.AuditoriaModule = Auditoria;
})(typeof window !== 'undefined' ? window : this);
