/**
 * ALCARAVAN — Motor Central de Trazabilidad y Auditoria SGB
 * Registra cada evento critico (creacion, modificacion, revocacion, eliminacion, pagos)
 * en 0ms via HaciendaStore (LocalForage -> Supabase -> Realtime).
 */
(function defineHaciendaAudit(global) {
    "use strict";

    function resolverActor(detalles) {
        const auth = global.HaciendaAuth;
        const user = auth && typeof auth.getUser === 'function' ? auth.getUser() : null;
        const profile = auth && typeof auth.getProfile === 'function' ? auth.getProfile() : null;

        if (user || profile) {
            return {
                usuario_id: (user && (user.id || user.user_id)) || (profile && profile.user_id) || 'funcionario',
                usuario_nombre: (profile && profile.nombre) || (user && user.nombre) || (user && user.email) || 'Funcionario',
                usuario_email: (profile && profile.email) || (user && user.email) || '',
                usuario_rol: (profile && profile.rol) || (user && user.rol) || 'funcionario'
            };
        }

        if (detalles && detalles.actor_contribuyente) {
            return {
                usuario_id: detalles.contribuyente_id || 'portal',
                usuario_nombre: detalles.actor_contribuyente,
                usuario_email: detalles.correo || '',
                usuario_rol: 'contribuyente'
            };
        }

        return {
            usuario_id: 'sistema',
            usuario_nombre: 'Sistema',
            usuario_email: '',
            usuario_rol: 'sistema'
        };
    }

    const Audit = {
        registrar: async function(modulo, accion, entidad, entidadId, detalles) {
            try {
                const store = global.HaciendaStore;
                if (!store || typeof store.set !== 'function') return null;

                const info = detalles && typeof detalles === 'object' ? detalles : {};
                const actor = resolverActor(info);
                const now = new Date().toISOString();

                const evento = {
                    id: (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function')
                        ? crypto.randomUUID()
                        : ('aud_' + Date.now() + '_' + Math.random().toString(36).slice(2, 8)),
                    modulo: String(modulo || 'sistema').toLowerCase(),
                    accion: String(accion || 'evento').toLowerCase(),
                    entidad: String(entidad || 'registro').toLowerCase(),
                    entidad_id: entidadId !== undefined && entidadId !== null ? String(entidadId) : null,
                    usuario_id: actor.usuario_id,
                    usuario_nombre: actor.usuario_nombre,
                    usuario_email: actor.usuario_email,
                    usuario_rol: actor.usuario_rol,
                    detalles: info,
                    created_at: now,
                    updated_at: now
                };

                return await store.set('hacienda_auditoria', evento);
            } catch (err) {
                console.warn('[HaciendaAudit] Error registrando evento:', err);
                return null;
            }
        }
    };

    global.HaciendaAudit = Audit;
})(typeof window !== 'undefined' ? window : this);
