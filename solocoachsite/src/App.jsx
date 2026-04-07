import { useEffect, useMemo, useState } from 'react'
import './App.css'
const TOKEN_STORAGE_KEY = 'solocoach_manager_portal_token'
const DEFAULT_USER_ROLE_ID = 2
const USER_ID_CLAIM = 'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'
const LOGIN_CLAIM = 'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'
const ROLE_CLAIM = 'http://schemas.microsoft.com/ws/2008/06/identity/claims/role'
const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL ?? '').trim()

const MANAGER_RESOURCE_KEYS = [
  'workout',
  'exercise',
  'trainingExercise',
  'groupsMuscle',
  'exerciseGroupsMuscle',
  'planWorkout',
]

const ADMIN_DATABASE_KEYS = [
  'role',
  'goal',
  'metricsUser',
  'workout',
  'exercise',
  'trainingExercise',
  'groupsMuscle',
  'exerciseGroupsMuscle',
  'planWorkout',
  'workoutCalendarAdmin',
  'workoutUserAdmin',
  'workoutUserLogAdmin',
]

const ENTITY_CONFIGS = {
  role: {
    key: 'role',
    title: 'Роли',
    apiPath: '/api/Role',
    idField: 'idRole',
    tableColumns: [{ key: 'roleName', label: 'Название роли' }],
    formFields: [
      { key: 'roleName', label: 'Название роли', type: 'text', required: true },
    ],
  },
  goal: {
    key: 'goal',
    title: 'Цели',
    apiPath: '/api/Goal',
    idField: 'idGoal',
    tableColumns: [
      { key: 'typeGoal', label: 'Тип цели' },
      { key: 'targetWeight', label: 'Целевой вес' },
      { key: 'status', label: 'Статус' },
      { key: 'dateStart', label: 'Старт', type: 'datetime-local' },
      { key: 'dateEnd', label: 'Финиш', type: 'datetime-local' },
    ],
    formFields: [
      { key: 'typeGoal', label: 'Тип цели', type: 'text', required: true },
      {
        key: 'targetWeight',
        label: 'Целевой вес (кг)',
        type: 'number',
        step: '0.1',
        required: true,
      },
      {
        key: 'dateStart',
        label: 'Дата начала',
        type: 'datetime-local',
        required: true,
      },
      {
        key: 'dateEnd',
        label: 'Дата окончания',
        type: 'datetime-local',
        required: true,
      },
      { key: 'status', label: 'Статус', type: 'text', required: true },
    ],
  },
  metricsUser: {
    key: 'metricsUser',
    title: 'Метрики пользователей',
    apiPath: '/api/MetricsUser',
    idField: 'idMetricsUser',
    tableColumns: [
      { key: 'age', label: 'Возраст' },
      { key: 'gender', label: 'Пол' },
      { key: 'height', label: 'Рост (см)' },
      { key: 'weight', label: 'Вес (кг)' },
      { key: 'goalId', label: 'Goal ID' },
    ],
    formFields: [
      { key: 'height', label: 'Рост (см)', type: 'number', step: '0.1', required: true },
      { key: 'weight', label: 'Вес (кг)', type: 'number', step: '0.1', required: true },
      { key: 'age', label: 'Возраст', type: 'number', required: true },
      { key: 'gender', label: 'Пол', type: 'text', required: true },
      {
        key: 'experienceLevel',
        label: 'Уровень опыта',
        type: 'text',
        emptyAsNull: true,
      },
      {
        key: 'activityLevel',
        label: 'Уровень активности',
        type: 'text',
        emptyAsNull: true,
      },
      { key: 'goalId', label: 'Goal ID', type: 'number', required: true },
    ],
  },
  workout: {
    key: 'workout',
    title: 'Тренировки',
    apiPath: '/api/Workout',
    idField: 'idWorkout',
    tableColumns: [
      { key: 'name', label: 'Название' },
      { key: 'description', label: 'Описание' },
      { key: 'duration', label: 'Длительность (мин)' },
      { key: 'complexity', label: 'Сложность' },
      { key: 'typeWorkout', label: 'Тип' },
    ],
    formFields: [
      { key: 'name', label: 'Название', type: 'text', required: true },
      { key: 'description', label: 'Описание', type: 'textarea', required: true },
      { key: 'duration', label: 'Длительность (мин)', type: 'number', required: true },
      { key: 'complexity', label: 'Сложность', type: 'text', required: true },
      { key: 'typeWorkout', label: 'Тип тренировки', type: 'text', required: true },
    ],
  },
  exercise: {
    key: 'exercise',
    title: 'Упражнения',
    apiPath: '/api/Exercise',
    idField: 'idExercise',
    tableColumns: [
      { key: 'name', label: 'Название' },
      { key: 'description', label: 'Описание' },
      { key: 'complexity', label: 'Сложность' },
      { key: 'pictureUrl', label: 'Ссылка на картинку' },
    ],
    formFields: [
      { key: 'name', label: 'Название', type: 'text', required: true },
      { key: 'description', label: 'Описание', type: 'textarea', emptyAsNull: true },
      { key: 'complexity', label: 'Сложность', type: 'text', emptyAsNull: true },
      { key: 'pictureUrl', label: 'Picture URL', type: 'text', required: true },
    ],
  },
  trainingExercise: {
    key: 'trainingExercise',
    title: 'Связка тренировка ↔ упражнение',
    apiPath: '/api/TrainingExercise',
    idField: 'idTrainingExercise',
    tableColumns: [
      { key: 'workoutId', label: 'Workout ID' },
      { key: 'exerciseId', label: 'Exercise ID' },
      { key: 'executionOrder', label: 'Порядок' },
      { key: 'sets', label: 'Подходы' },
      { key: 'repetitions', label: 'Повторения' },
      { key: 'restTime', label: 'Отдых (сек)' },
    ],
    formFields: [
      { key: 'workoutId', label: 'Workout ID', type: 'number', required: true },
      { key: 'exerciseId', label: 'Exercise ID', type: 'number', required: true },
      { key: 'executionOrder', label: 'Порядок', type: 'number', required: true },
      { key: 'repetitions', label: 'Повторения', type: 'number', required: true },
      { key: 'sets', label: 'Подходы', type: 'number', required: true },
      { key: 'restTime', label: 'Отдых (сек)', type: 'number', required: true },
    ],
  },
  groupsMuscle: {
    key: 'groupsMuscle',
    title: 'Группы мышц',
    apiPath: '/api/GroupsMuscle',
    idField: 'idGroupsMuscle',
    tableColumns: [{ key: 'name', label: 'Название группы' }],
    formFields: [{ key: 'name', label: 'Название', type: 'text', required: true }],
  },
  exerciseGroupsMuscle: {
    key: 'exerciseGroupsMuscle',
    title: 'Связка упражнение ↔ группа мышц',
    apiPath: '/api/ExerciseGroupsMuscle',
    idField: 'idExerciseGroupsMuscle',
    tableColumns: [
      { key: 'exerciseId', label: 'Exercise ID' },
      { key: 'groupsMusclesId', label: 'GroupsMuscle ID' },
    ],
    formFields: [
      { key: 'exerciseId', label: 'Exercise ID', type: 'number', required: true },
      {
        key: 'groupsMusclesId',
        label: 'GroupsMuscle ID',
        type: 'number',
        required: true,
      },
    ],
  },
  planWorkout: {
    key: 'planWorkout',
    title: 'Планы тренировок',
    apiPath: '/api/PlanWorkout',
    idField: 'idPlanWorkout',
    tableColumns: [
      { key: 'userId', label: 'User ID' },
      { key: 'workoutId', label: 'Workout ID' },
      { key: 'status', label: 'Статус' },
      { key: 'source', label: 'Источник' },
    ],
    formFields: [
      { key: 'userId', label: 'User ID', type: 'number', required: true },
      { key: 'workoutId', label: 'Workout ID', type: 'number', required: true },
      { key: 'status', label: 'Статус', type: 'text', required: true },
      { key: 'source', label: 'Источник', type: 'text', emptyAsNull: true },
    ],
  },
  workoutCalendarAdmin: {
    key: 'workoutCalendarAdmin',
    title: 'Календарь тренировок',
    apiPath: '/api/WorkoutCalendar/admin',
    idField: 'idWorkoutCalendar',
    tableColumns: [
      { key: 'userId', label: 'User ID' },
      { key: 'workoutId', label: 'Workout ID' },
      { key: 'status', label: 'Статус' },
      { key: 'date', label: 'Дата', type: 'datetime-local' },
    ],
    formFields: [
      { key: 'userId', label: 'User ID', type: 'number', required: true },
      { key: 'workoutId', label: 'Workout ID', type: 'number', required: true },
      { key: 'status', label: 'Статус', type: 'text', emptyAsNull: true },
      { key: 'date', label: 'Дата', type: 'datetime-local', required: true },
    ],
  },
  workoutUserAdmin: {
    key: 'workoutUserAdmin',
    title: 'Сессии тренировок пользователей',
    apiPath: '/api/WorkoutUser/admin',
    idField: 'idWorkoutUser',
    tableColumns: [
      { key: 'userId', label: 'User ID' },
      { key: 'workoutId', label: 'Workout ID' },
      { key: 'duration', label: 'Длительность (мин)' },
      { key: 'status', label: 'Статус' },
      { key: 'date', label: 'Дата', type: 'datetime-local' },
    ],
    formFields: [
      { key: 'userId', label: 'User ID', type: 'number', required: true },
      { key: 'workoutId', label: 'Workout ID', type: 'number', required: true },
      { key: 'duration', label: 'Длительность (мин)', type: 'number', required: true },
      { key: 'status', label: 'Статус', type: 'text', emptyAsNull: true },
      { key: 'date', label: 'Дата', type: 'datetime-local', required: true },
    ],
  },
  workoutUserLogAdmin: {
    key: 'workoutUserLogAdmin',
    title: 'Логи тренировок',
    apiPath: '/api/WorkoutUserLog/admin',
    idField: 'idWorkoutUserLog',
    tableColumns: [
      { key: 'workoutUserId', label: 'WorkoutUser ID' },
      { key: 'workoutId', label: 'Workout ID' },
      { key: 'repetitions', label: 'Повторения' },
      { key: 'sets', label: 'Подходы' },
      { key: 'weight', label: 'Вес' },
      { key: 'status', label: 'Статус' },
    ],
    formFields: [
      { key: 'workoutUserId', label: 'WorkoutUser ID', type: 'number', required: true },
      { key: 'workoutId', label: 'Workout ID', type: 'number', required: true },
      { key: 'repetitions', label: 'Повторения', type: 'number', required: true },
      { key: 'sets', label: 'Подходы', type: 'number', required: true },
      { key: 'weight', label: 'Вес', type: 'number', step: '0.1', required: true },
      { key: 'status', label: 'Статус', type: 'text', emptyAsNull: true },
    ],
  },
}

function App() {
  const [token, setToken] = useState(() => readStoredToken())
  const [roles, setRoles] = useState([])
  const [rolesLoading, setRolesLoading] = useState(false)
  const [rolesError, setRolesError] = useState('')
  const [authBusy, setAuthBusy] = useState(false)
  const [authError, setAuthError] = useState('')
  const [workspace, setWorkspace] = useState('manager')

  const session = useMemo(() => parseJwtSession(token), [token])

  useEffect(() => {
    if (!token || !session) {
      setRoles([])
      setRolesError('')
      return
    }

    let isCancelled = false
    const loadRoles = async () => {
      setRolesLoading(true)
      setRolesError('')
      try {
        const result = await apiRequest('/api/Role', { token })
        if (!isCancelled) {
          setRoles(ensureArray(result))
        }
      } catch (error) {
        if (!isCancelled) {
          setRoles([])
          setRolesError(error.message)
        }
      } finally {
        if (!isCancelled) {
          setRolesLoading(false)
        }
      }
    }

    loadRoles()

    return () => {
      isCancelled = true
    }
  }, [token, session])

  const currentRoleName = useMemo(() => {
    if (!session) {
      return ''
    }
    const role = roles.find(
      (item) => toNullableNumber(getValue(item, 'idRole')) === session.roleId,
    )
    if (!role) {
      return `Role ${session.roleId}`
    }
    return String(getValue(role, 'roleName') ?? '')
  }, [roles, session])

  const access = useMemo(() => {
    if (!session) {
      return { admin: false, manager: false }
    }
    return resolveRoleAccess(session.roleId, currentRoleName)
  }, [session, currentRoleName])

  const workspaceTabs = useMemo(() => {
    const tabs = []
    if (access.manager) {
      tabs.push({ key: 'manager', label: 'Кабинет менеджера' })
    }
    if (access.admin) {
      tabs.push({ key: 'admin', label: 'Кабинет администратора' })
    }
    return tabs
  }, [access])

  useEffect(() => {
    if (workspaceTabs.length === 0) {
      return
    }
    const exists = workspaceTabs.some((tab) => tab.key === workspace)
    if (!exists) {
      setWorkspace(workspaceTabs[0].key)
    }
  }, [workspaceTabs, workspace])

  const handleLogin = async (login, password) => {
    setAuthBusy(true)
    setAuthError('')
    try {
      const result = await apiRequest('/api/auth/login', {
        method: 'POST',
        query: { login, password },
      })

      const nextToken = String(getValue(result, 'token') ?? '')
      if (!nextToken) {
        throw new Error('Сервер не вернул JWT токен.')
      }

      const parsed = parseJwtSession(nextToken)
      if (!parsed) {
        throw new Error('Получен некорректный или просроченный токен.')
      }

      writeStoredToken(nextToken)
      setToken(nextToken)
    } catch (error) {
      setAuthError(error.message)
    } finally {
      setAuthBusy(false)
    }
  }

  const handleLogout = (message = '') => {
    clearStoredToken()
    setToken('')
    setRoles([])
    setWorkspace('manager')
    setAuthError(message)
  }

  if (!token || !session) {
    return (
      <LoginScreen
        onLogin={handleLogin}
        isBusy={authBusy}
        error={authError || (token && !session ? 'Сессия истекла. Войдите снова.' : '')}
      />
    )
  }

  if (!access.manager && !access.admin) {
    return (
      <div className="shell">
        <header className="topbar">
          <div>
            <h1 className="topbar-title">SoloCoach Control Center</h1>
            <p className="topbar-subtitle">
              Недостаточно прав для доступа к менеджерскому или админскому разделу.
            </p>
          </div>
          <button
            type="button"
            className="btn btn-outline"
            onClick={() => handleLogout()}
          >
            Выйти
          </button>
        </header>
      </div>
    )
  }

  return (
    <div className="shell">
      <header className="topbar">
        <div>
          <h1 className="topbar-title">SoloCoach Control Center</h1>
          <p className="topbar-subtitle">
            {session.login} · {currentRoleName}
            {rolesLoading ? ' · загрузка ролей...' : ''}
            {rolesError ? ` · ${rolesError}` : ''}
          </p>
        </div>
        <div className="topbar-actions">
          <span className={`badge ${access.admin ? 'badge-admin' : 'badge-manager'}`}>
            {access.admin ? 'ADMIN' : 'MANAGER'}
          </span>
          <button
            type="button"
            className="btn btn-outline"
            onClick={() => handleLogout()}
          >
            Выйти
          </button>
        </div>
      </header>

      <nav className="workspace-tabs">
        {workspaceTabs.map((tab) => (
          <button
            key={tab.key}
            type="button"
            className={`tab-button ${workspace === tab.key ? 'tab-button--active' : ''}`}
            onClick={() => setWorkspace(tab.key)}
          >
            {tab.label}
          </button>
        ))}
      </nav>

      <main className="content">
        {workspace === 'manager' ? (
          <ManagerWorkspace token={token} />
        ) : (
          <AdminWorkspace token={token} roles={roles} />
        )}
      </main>
    </div>
  )
}

function LoginScreen({ onLogin, isBusy, error }) {
  const [login, setLogin] = useState('')
  const [password, setPassword] = useState('')

  const submit = async (event) => {
    event.preventDefault()
    await onLogin(login.trim(), password)
  }

  return (
    <div className="login-page">
      <form className="login-card" onSubmit={submit}>
        <h1 className="login-title">SoloCoach</h1>
        <p className="login-subtitle">Панель менеджеров и администраторов</p>
        {error ? <div className="error-banner">{error}</div> : null}

        <label className="field">
          <span>Логин</span>
          <input
            type="text"
            value={login}
            onChange={(event) => setLogin(event.target.value)}
            required
            autoComplete="username"
          />
        </label>

        <label className="field">
          <span>Пароль</span>
          <input
            type="password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            required
            autoComplete="current-password"
          />
        </label>

        <button type="submit" className="btn btn-primary" disabled={isBusy}>
          {isBusy ? 'Вход...' : 'Войти'}
        </button>
      </form>
    </div>
  )
}

function ManagerWorkspace({ token }) {
  const [activeTab, setActiveTab] = useState('analytics')
  const tabs = [
    { key: 'analytics', label: 'Аналитика' },
    ...MANAGER_RESOURCE_KEYS.map((key) => ({
      key,
      label: ENTITY_CONFIGS[key].title,
    })),
  ]

  useEffect(() => {
    const exists = tabs.some((tab) => tab.key === activeTab)
    if (!exists) {
      setActiveTab(tabs[0].key)
    }
  }, [tabs, activeTab])

  return (
    <section className="panel">
      <header className="panel-header">
        <h2>Раздел менеджера</h2>
        <p>Контент тренировок и аналитика пользователей</p>
      </header>

      <div className="subtabs">
        {tabs.map((tab) => (
          <button
            key={tab.key}
            type="button"
            className={`tab-button tab-button--sub ${activeTab === tab.key ? 'tab-button--active' : ''}`}
            onClick={() => setActiveTab(tab.key)}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {activeTab === 'analytics' ? (
        <AnalyticsPanel token={token} />
      ) : (
        <CrudSection token={token} config={ENTITY_CONFIGS[activeTab]} />
      )}
    </section>
  )
}

function AdminWorkspace({ token, roles }) {
  const [activeTab, setActiveTab] = useState('logs')
  const [selectedDatabaseTable, setSelectedDatabaseTable] = useState(
    ADMIN_DATABASE_KEYS[0],
  )

  const tabs = [
    { key: 'logs', label: 'Логи приложения' },
    { key: 'users', label: 'Пользователи' },
    { key: 'database', label: 'База данных' },
  ]

  return (
    <section className="panel">
      <header className="panel-header">
        <h2>Раздел администратора</h2>
        <p>Логи, пользователи, полный CRUD по таблицам</p>
      </header>

      <div className="subtabs">
        {tabs.map((tab) => (
          <button
            key={tab.key}
            type="button"
            className={`tab-button tab-button--sub ${activeTab === tab.key ? 'tab-button--active' : ''}`}
            onClick={() => setActiveTab(tab.key)}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {activeTab === 'logs' ? <LogsPanel token={token} /> : null}
      {activeTab === 'users' ? <UserManagementSection token={token} roles={roles} /> : null}
      {activeTab === 'database' ? (
        <>
          <div className="panel-actions">
            <label className="field field-inline">
              <span>Таблица:</span>
              <select
                value={selectedDatabaseTable}
                onChange={(event) => setSelectedDatabaseTable(event.target.value)}
              >
                {ADMIN_DATABASE_KEYS.map((key) => (
                  <option key={key} value={key}>
                    {ENTITY_CONFIGS[key].title}
                  </option>
                ))}
              </select>
            </label>
          </div>
          <CrudSection token={token} config={ENTITY_CONFIGS[selectedDatabaseTable]} />
        </>
      ) : null}
    </section>
  )
}

function AnalyticsPanel({ token }) {
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [snapshot, setSnapshot] = useState(null)
  const [refreshKey, setRefreshKey] = useState(0)

  useEffect(() => {
    let isCancelled = false

    const load = async () => {
      setLoading(true)
      setError('')
      try {
        const [usersRaw, metricsRaw, rolesRaw, goalsRaw, workoutsRaw, exercisesRaw, plansRaw] =
          await Promise.all([
            apiRequest('/api/User', { token }),
            apiRequest('/api/MetricsUser', { token }),
            apiRequest('/api/Role', { token }),
            apiRequest('/api/Goal', { token }),
            apiRequest('/api/Workout', { token }),
            apiRequest('/api/Exercise', { token }),
            apiRequest('/api/PlanWorkout', { token }),
          ])

        const users = ensureArray(usersRaw)
        const metrics = ensureArray(metricsRaw)
        const roles = ensureArray(rolesRaw)
        const goals = ensureArray(goalsRaw)
        const workouts = ensureArray(workoutsRaw)
        const exercises = ensureArray(exercisesRaw)
        const plans = ensureArray(plansRaw)

        const roleNameById = new Map(
          roles.map((role) => [
            toNullableNumber(getValue(role, 'idRole')),
            String(getValue(role, 'roleName') ?? ''),
          ]),
        )

        const roleDistribution = countBy(users, (user) => {
          const roleId = toNullableNumber(getValue(user, 'roleId'))
          return roleNameById.get(roleId) ?? `Role ${roleId ?? 'N/A'}`
        })

        const metricsById = new Map(
          metrics.map((item) => [toNullableNumber(getValue(item, 'idMetricsUser')), item]),
        )

        const usersWithMetrics = users.filter((user) => {
          const metricsId = toNullableNumber(getValue(user, 'metricsUserId'))
          return metricsById.has(metricsId)
        }).length

        const ages = metrics
          .map((item) => toNullableNumber(getValue(item, 'age')))
          .filter((age) => Number.isFinite(age))

        const avgAge = ages.length
          ? ages.reduce((sum, value) => sum + value, 0) / ages.length
          : null

        const ageBuckets = {
          '< 18': 0,
          '18 - 25': 0,
          '26 - 35': 0,
          '36 - 50': 0,
          '50+': 0,
        }

        ages.forEach((age) => {
          if (age < 18) {
            ageBuckets['< 18'] += 1
          } else if (age <= 25) {
            ageBuckets['18 - 25'] += 1
          } else if (age <= 35) {
            ageBuckets['26 - 35'] += 1
          } else if (age <= 50) {
            ageBuckets['36 - 50'] += 1
          } else {
            ageBuckets['50+'] += 1
          }
        })

        const genderDistribution = countBy(metrics, (item) => {
          const gender = String(getValue(item, 'gender') ?? '').trim()
          return gender || 'Не указан'
        })

        const activityDistribution = countBy(metrics, (item) => {
          const value = String(getValue(item, 'activityLevel') ?? '').trim()
          return value || 'Не указан'
        })

        if (!isCancelled) {
          setSnapshot({
            usersTotal: users.length,
            usersWithMetrics,
            avgAge,
            goalsTotal: goals.length,
            workoutsTotal: workouts.length,
            exercisesTotal: exercises.length,
            plansTotal: plans.length,
            roleDistribution,
            ageBuckets,
            genderDistribution,
            activityDistribution,
          })
        }
      } catch (loadError) {
        if (!isCancelled) {
          setError(loadError.message)
          setSnapshot(null)
        }
      } finally {
        if (!isCancelled) {
          setLoading(false)
        }
      }
    }

    load()

    return () => {
      isCancelled = true
    }
  }, [token, refreshKey])

  return (
    <section className="panel-block">
      <div className="panel-actions">
        <button
          type="button"
          className="btn btn-outline"
          onClick={() => setRefreshKey((value) => value + 1)}
          disabled={loading}
        >
          Обновить аналитику
        </button>
      </div>

      {loading ? <p>Загрузка аналитики...</p> : null}
      {error ? <div className="error-banner">{error}</div> : null}

      {!loading && !error && snapshot ? (
        <>
          <div className="stats-grid">
            <StatCard label="Пользователей" value={snapshot.usersTotal} />
            <StatCard label="С метриками" value={snapshot.usersWithMetrics} />
            <StatCard
              label="Средний возраст"
              value={snapshot.avgAge ? snapshot.avgAge.toFixed(1) : '—'}
            />
            <StatCard label="Целей" value={snapshot.goalsTotal} />
            <StatCard label="Тренировок" value={snapshot.workoutsTotal} />
            <StatCard label="Упражнений" value={snapshot.exercisesTotal} />
            <StatCard label="Планов тренировок" value={snapshot.plansTotal} />
          </div>

          <div className="distribution-grid">
            <DistributionCard title="Роли пользователей" data={snapshot.roleDistribution} />
            <DistributionCard title="Возрастные группы" data={snapshot.ageBuckets} />
            <DistributionCard title="Пол" data={snapshot.genderDistribution} />
            <DistributionCard title="Уровень активности" data={snapshot.activityDistribution} />
          </div>
        </>
      ) : null}
    </section>
  )
}

function LogsPanel({ token }) {
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [search, setSearch] = useState('')
  const [logs, setLogs] = useState([])
  const [workoutUsers, setWorkoutUsers] = useState([])
  const [users, setUsers] = useState([])
  const [workouts, setWorkouts] = useState([])
  const [refreshKey, setRefreshKey] = useState(0)

  useEffect(() => {
    let isCancelled = false
    const load = async () => {
      setLoading(true)
      setError('')
      try {
        const [logsRaw, workoutUsersRaw, usersRaw, workoutsRaw] = await Promise.all([
          apiRequest('/api/WorkoutUserLog/admin', { token }),
          apiRequest('/api/WorkoutUser/admin', { token }),
          apiRequest('/api/User', { token }),
          apiRequest('/api/Workout', { token }),
        ])

        if (!isCancelled) {
          setLogs(ensureArray(logsRaw))
          setWorkoutUsers(ensureArray(workoutUsersRaw))
          setUsers(ensureArray(usersRaw))
          setWorkouts(ensureArray(workoutsRaw))
        }
      } catch (loadError) {
        if (!isCancelled) {
          setError(loadError.message)
        }
      } finally {
        if (!isCancelled) {
          setLoading(false)
        }
      }
    }

    load()
    return () => {
      isCancelled = true
    }
  }, [token, refreshKey])

  const workoutUserById = useMemo(
    () =>
      new Map(
        workoutUsers.map((item) => [toNullableNumber(getValue(item, 'idWorkoutUser')), item]),
      ),
    [workoutUsers],
  )
  const userById = useMemo(
    () => new Map(users.map((item) => [toNullableNumber(getValue(item, 'idUser')), item])),
    [users],
  )
  const workoutById = useMemo(
    () =>
      new Map(workouts.map((item) => [toNullableNumber(getValue(item, 'idWorkout')), item])),
    [workouts],
  )

  const filteredLogs = useMemo(() => {
    const query = search.trim().toLowerCase()
    if (!query) {
      return logs
    }

    return logs.filter((log) => {
      const workoutUser = workoutUserById.get(toNullableNumber(getValue(log, 'workoutUserId')))
      const user = userById.get(toNullableNumber(getValue(workoutUser, 'userId')))
      const workout = workoutById.get(toNullableNumber(getValue(log, 'workoutId')))
      const values = [
        getValue(log, 'idWorkoutUserLog'),
        getValue(log, 'workoutUserId'),
        getValue(log, 'workoutId'),
        getValue(log, 'status'),
        getValue(log, 'repetitions'),
        getValue(log, 'sets'),
        getValue(log, 'weight'),
        getValue(workoutUser, 'date'),
        getValue(user, 'login'),
        getValue(user, 'name'),
        getValue(workout, 'name'),
      ]
      return values.some((value) => String(value ?? '').toLowerCase().includes(query))
    })
  }, [logs, workoutUserById, userById, workoutById, search])

  return (
    <section className="panel-block">
      <div className="panel-actions">
        <label className="field field-inline grow">
          <span>Поиск по логам:</span>
          <input
            type="search"
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="login, workout, статус..."
          />
        </label>
        <button
          type="button"
          className="btn btn-outline"
          onClick={() => setRefreshKey((value) => value + 1)}
          disabled={loading}
        >
          Обновить
        </button>
      </div>

      {loading ? <p>Загрузка логов...</p> : null}
      {error ? <div className="error-banner">{error}</div> : null}

      {!loading && !error ? (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Пользователь</th>
                <th>Тренировка</th>
                <th>Дата сессии</th>
                <th>Повт.</th>
                <th>Подх.</th>
                <th>Вес</th>
                <th>Статус</th>
              </tr>
            </thead>
            <tbody>
              {filteredLogs.map((log) => {
                const logId = toNullableNumber(getValue(log, 'idWorkoutUserLog'))
                const workoutUser = workoutUserById.get(toNullableNumber(getValue(log, 'workoutUserId')))
                const user = userById.get(toNullableNumber(getValue(workoutUser, 'userId')))
                const workout = workoutById.get(toNullableNumber(getValue(log, 'workoutId')))
                return (
                  <tr key={logId ?? `log-${Math.random()}`}>
                    <td>{logId ?? '—'}</td>
                    <td>{String(getValue(user, 'login') ?? getValue(user, 'name') ?? '—')}</td>
                    <td>{String(getValue(workout, 'name') ?? getValue(log, 'workoutId') ?? '—')}</td>
                    <td>{formatDateTime(getValue(workoutUser, 'date'))}</td>
                    <td>{String(getValue(log, 'repetitions') ?? '—')}</td>
                    <td>{String(getValue(log, 'sets') ?? '—')}</td>
                    <td>{String(getValue(log, 'weight') ?? '—')}</td>
                    <td>{String(getValue(log, 'status') ?? '—')}</td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>
      ) : null}
    </section>
  )
}

function UserManagementSection({ token, roles }) {
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [search, setSearch] = useState('')
  const [editing, setEditing] = useState(null)
  const [createForm, setCreateForm] = useState({
    name: '',
    login: '',
    email: '',
    password: '',
    roleId: '',
    metricsUserId: '',
  })

  const roleOptions = useMemo(
    () =>
      ensureArray(roles)
        .map((role) => ({
          id: toNullableNumber(getValue(role, 'idRole')),
          name: String(getValue(role, 'roleName') ?? ''),
        }))
        .filter((role) => role.id != null),
    [roles],
  )

  const defaultRoleId = useMemo(() => {
    const userRole = roleOptions.find((role) => {
      const normalized = role.name.toLowerCase()
      return normalized.includes('user') || normalized.includes('пользоват')
    })
    return userRole?.id ?? DEFAULT_USER_ROLE_ID
  }, [roleOptions])

  useEffect(() => {
    setCreateForm((previous) => ({
      ...previous,
      roleId: previous.roleId || String(defaultRoleId),
    }))
  }, [defaultRoleId])

  useEffect(() => {
    let isCancelled = false
    const load = async () => {
      setLoading(true)
      setError('')
      try {
        const list = await fetchUsers(token)
        if (!isCancelled) {
          setUsers(list)
        }
      } catch (loadError) {
        if (!isCancelled) {
          setError(loadError.message)
        }
      } finally {
        if (!isCancelled) {
          setLoading(false)
        }
      }
    }
    load()
    return () => {
      isCancelled = true
    }
  }, [token])

  const filteredUsers = useMemo(() => {
    const query = search.trim().toLowerCase()
    if (!query) {
      return users
    }
    return users.filter((user) => {
      const values = [
        getValue(user, 'idUser'),
        getValue(user, 'name'),
        getValue(user, 'login'),
        getValue(user, 'email'),
        getValue(user, 'roleId'),
      ]
      return values.some((value) => String(value ?? '').toLowerCase().includes(query))
    })
  }, [users, search])

  const createUser = async (event) => {
    event.preventDefault()
    setSaving(true)
    setError('')
    try {
      const name = createForm.name.trim()
      const login = createForm.login.trim()
      const email = createForm.email.trim()
      const password = createForm.password
      const roleId = toNullableNumber(createForm.roleId) ?? defaultRoleId
      const metricsUserId = toNullableNumber(createForm.metricsUserId)

      const currentIds = new Set(
        users
          .map((user) => toNullableNumber(getValue(user, 'idUser')))
          .filter((id) => id != null),
      )

      await apiRequest('/api/auth/register', {
        method: 'POST',
        body: { name, login, password, email },
      })

      const refreshed = await fetchUsers(token)
      setUsers(refreshed)

      const created =
        refreshed.find((user) => !currentIds.has(toNullableNumber(getValue(user, 'idUser')))) ??
        refreshed.find(
          (user) =>
            String(getValue(user, 'login') ?? '').toLowerCase() === login.toLowerCase(),
        )

      if (!created) {
        throw new Error('Пользователь создан, но не найден в списке для назначения роли.')
      }

      const createdId = toNullableNumber(getValue(created, 'idUser'))
      if (createdId == null) {
        throw new Error('Не удалось определить ID нового пользователя.')
      }

      const payload = {
        idUser: createdId,
        name: String(getValue(created, 'name') ?? name),
        login: String(getValue(created, 'login') ?? login),
        email: String(getValue(created, 'email') ?? email),
        roleId,
        metricsUserId,
      }

      await apiRequest(`/api/User/${createdId}`, {
        method: 'PUT',
        token,
        body: payload,
      })

      const afterUpdate = await fetchUsers(token)
      setUsers(afterUpdate)

      setCreateForm({
        name: '',
        login: '',
        email: '',
        password: '',
        roleId: String(defaultRoleId),
        metricsUserId: '',
      })
    } catch (createError) {
      setError(createError.message)
    } finally {
      setSaving(false)
    }
  }

  const startEdit = (user) => {
    setEditing({
      idUser: toNullableNumber(getValue(user, 'idUser')),
      name: String(getValue(user, 'name') ?? ''),
      login: String(getValue(user, 'login') ?? ''),
      email: String(getValue(user, 'email') ?? ''),
      roleId: String(toNullableNumber(getValue(user, 'roleId')) ?? ''),
      metricsUserId: toNullableNumber(getValue(user, 'metricsUserId')) ?? '',
    })
  }

  const saveEdit = async (event) => {
    event.preventDefault()
    if (!editing?.idUser) {
      return
    }
    setSaving(true)
    setError('')
    try {
      await apiRequest(`/api/User/${editing.idUser}`, {
        method: 'PUT',
        token,
        body: {
          idUser: editing.idUser,
          name: editing.name.trim(),
          login: editing.login.trim(),
          email: editing.email.trim(),
          roleId: toNullableNumber(editing.roleId) ?? defaultRoleId,
          metricsUserId: toNullableNumber(editing.metricsUserId),
        },
      })
      const refreshed = await fetchUsers(token)
      setUsers(refreshed)
      setEditing(null)
    } catch (saveError) {
      setError(saveError.message)
    } finally {
      setSaving(false)
    }
  }

  const removeUser = async (user) => {
    const userId = toNullableNumber(getValue(user, 'idUser'))
    if (!userId) {
      return
    }
    const isConfirmed = window.confirm(
      `Удалить пользователя ${String(getValue(user, 'login') ?? userId)}?`,
    )
    if (!isConfirmed) {
      return
    }
    setSaving(true)
    setError('')
    try {
      await apiRequest(`/api/User/${userId}`, {
        method: 'DELETE',
        token,
      })
      const refreshed = await fetchUsers(token)
      setUsers(refreshed)
      if (editing?.idUser === userId) {
        setEditing(null)
      }
    } catch (deleteError) {
      setError(deleteError.message)
    } finally {
      setSaving(false)
    }
  }

  return (
    <section className="panel-block">
      {error ? <div className="error-banner">{error}</div> : null}

      <div className="split-layout">
        <form className="form-card" onSubmit={createUser}>
          <h3>Создать пользователя</h3>
          <label className="field">
            <span>Имя</span>
            <input
              value={createForm.name}
              onChange={(event) =>
                setCreateForm((previous) => ({ ...previous, name: event.target.value }))
              }
              required
            />
          </label>
          <label className="field">
            <span>Логин</span>
            <input
              value={createForm.login}
              onChange={(event) =>
                setCreateForm((previous) => ({ ...previous, login: event.target.value }))
              }
              required
            />
          </label>
          <label className="field">
            <span>Email</span>
            <input
              type="email"
              value={createForm.email}
              onChange={(event) =>
                setCreateForm((previous) => ({ ...previous, email: event.target.value }))
              }
              required
            />
          </label>
          <label className="field">
            <span>Пароль</span>
            <input
              type="password"
              value={createForm.password}
              onChange={(event) =>
                setCreateForm((previous) => ({ ...previous, password: event.target.value }))
              }
              minLength={8}
              required
            />
          </label>
          <label className="field">
            <span>Роль</span>
            <select
              value={createForm.roleId}
              onChange={(event) =>
                setCreateForm((previous) => ({ ...previous, roleId: event.target.value }))
              }
              required
            >
              {roleOptions.map((role) => (
                <option key={role.id} value={role.id}>
                  {role.name} (ID: {role.id})
                </option>
              ))}
            </select>
          </label>
          <label className="field">
            <span>MetricsUser ID (опционально)</span>
            <input
              type="number"
              value={createForm.metricsUserId}
              onChange={(event) =>
                setCreateForm((previous) => ({
                  ...previous,
                  metricsUserId: event.target.value,
                }))
              }
            />
          </label>
          <button type="submit" className="btn btn-primary" disabled={saving}>
            {saving ? 'Сохранение...' : 'Создать'}
          </button>
        </form>

        {editing ? (
          <form className="form-card" onSubmit={saveEdit}>
            <h3>Редактирование пользователя #{editing.idUser}</h3>
            <label className="field">
              <span>Имя</span>
              <input
                value={editing.name}
                onChange={(event) =>
                  setEditing((previous) => ({ ...previous, name: event.target.value }))
                }
                required
              />
            </label>
            <label className="field">
              <span>Логин</span>
              <input
                value={editing.login}
                onChange={(event) =>
                  setEditing((previous) => ({ ...previous, login: event.target.value }))
                }
                required
              />
            </label>
            <label className="field">
              <span>Email</span>
              <input
                type="email"
                value={editing.email}
                onChange={(event) =>
                  setEditing((previous) => ({ ...previous, email: event.target.value }))
                }
                required
              />
            </label>
            <label className="field">
              <span>Роль</span>
              <select
                value={editing.roleId}
                onChange={(event) =>
                  setEditing((previous) => ({ ...previous, roleId: event.target.value }))
                }
                required
              >
                {roleOptions.map((role) => (
                  <option key={role.id} value={role.id}>
                    {role.name} (ID: {role.id})
                  </option>
                ))}
              </select>
            </label>
            <label className="field">
              <span>MetricsUser ID</span>
              <input
                type="number"
                value={editing.metricsUserId}
                onChange={(event) =>
                  setEditing((previous) => ({
                    ...previous,
                    metricsUserId: event.target.value,
                  }))
                }
              />
            </label>
            <div className="actions-row">
              <button type="submit" className="btn btn-primary" disabled={saving}>
                {saving ? 'Сохранение...' : 'Сохранить'}
              </button>
              <button
                type="button"
                className="btn btn-outline"
                onClick={() => setEditing(null)}
              >
                Отмена
              </button>
            </div>
          </form>
        ) : null}
      </div>

      <div className="panel-actions">
        <label className="field field-inline grow">
          <span>Поиск:</span>
          <input
            type="search"
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="id, login, email..."
          />
        </label>
      </div>

      {loading ? <p>Загрузка пользователей...</p> : null}
      {!loading ? (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Имя</th>
                <th>Логин</th>
                <th>Email</th>
                <th>Role ID</th>
                <th>Metrics ID</th>
                <th>Действия</th>
              </tr>
            </thead>
            <tbody>
              {filteredUsers.map((user) => {
                const userId = toNullableNumber(getValue(user, 'idUser'))
                return (
                  <tr key={userId ?? `user-${Math.random()}`}>
                    <td>{String(getValue(user, 'idUser') ?? '—')}</td>
                    <td>{String(getValue(user, 'name') ?? '—')}</td>
                    <td>{String(getValue(user, 'login') ?? '—')}</td>
                    <td>{String(getValue(user, 'email') ?? '—')}</td>
                    <td>{String(getValue(user, 'roleId') ?? '—')}</td>
                    <td>{String(getValue(user, 'metricsUserId') ?? '—')}</td>
                    <td>
                      <div className="actions-row">
                        <button
                          type="button"
                          className="btn btn-outline btn-small"
                          onClick={() => startEdit(user)}
                        >
                          Изменить
                        </button>
                        <button
                          type="button"
                          className="btn btn-danger btn-small"
                          onClick={() => removeUser(user)}
                        >
                          Удалить
                        </button>
                      </div>
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>
      ) : null}
    </section>
  )
}

function CrudSection({ token, config }) {
  const [rows, setRows] = useState([])
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [formError, setFormError] = useState('')
  const [search, setSearch] = useState('')
  const [mode, setMode] = useState('create')
  const [editingRecord, setEditingRecord] = useState(null)
  const [formValues, setFormValues] = useState(() => createFormValues(config))

  const loadRows = async () => {
    setLoading(true)
    setError('')
    try {
      const data = await apiRequest(config.apiPath, { token })
      const list = ensureArray(data)
      setRows(
        [...list].sort((a, b) => {
          const aId = toNullableNumber(getValue(a, config.idField)) ?? 0
          const bId = toNullableNumber(getValue(b, config.idField)) ?? 0
          return bId - aId
        }),
      )
    } catch (loadError) {
      setError(loadError.message)
      setRows([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    setMode('create')
    setEditingRecord(null)
    setFormValues(createFormValues(config))
  }, [config])

  useEffect(() => {
    let isCancelled = false
    const load = async () => {
      setLoading(true)
      setError('')
      try {
        const data = await apiRequest(config.apiPath, { token })
        if (!isCancelled) {
          const list = ensureArray(data)
          setRows(
            [...list].sort((a, b) => {
              const aId = toNullableNumber(getValue(a, config.idField)) ?? 0
              const bId = toNullableNumber(getValue(b, config.idField)) ?? 0
              return bId - aId
            }),
          )
        }
      } catch (loadError) {
        if (!isCancelled) {
          setError(loadError.message)
          setRows([])
        }
      } finally {
        if (!isCancelled) {
          setLoading(false)
        }
      }
    }
    load()
    return () => {
      isCancelled = true
    }
  }, [token, config])

  const filteredRows = useMemo(() => {
    const query = search.trim().toLowerCase()
    if (!query) {
      return rows
    }

    const allKeys = [config.idField, ...config.tableColumns.map((column) => column.key)]
    return rows.filter((row) =>
      allKeys.some((key) => String(getValue(row, key) ?? '').toLowerCase().includes(query)),
    )
  }, [rows, search, config])

  const startCreate = () => {
    setMode('create')
    setEditingRecord(null)
    setFormValues(createFormValues(config))
    setFormError('')
  }

  const startEdit = (record) => {
    setMode('edit')
    setEditingRecord(record)
    setFormValues(createFormValues(config, record))
    setFormError('')
  }

  const submitForm = async (event) => {
    event.preventDefault()
    setSaving(true)
    setFormError('')
    try {
      if (mode === 'edit') {
        const id = toNullableNumber(getValue(editingRecord, config.idField))
        if (!id) {
          throw new Error('Не найден идентификатор записи для обновления.')
        }
        const payload = buildPayload(config, formValues, id)
        await apiRequest(`${config.apiPath}/${id}`, {
          method: 'PUT',
          token,
          body: payload,
        })
      } else {
        const payload = buildPayload(config, formValues)
        await apiRequest(config.apiPath, {
          method: 'POST',
          token,
          body: payload,
        })
      }

      startCreate()
      await loadRows()
    } catch (submitError) {
      setFormError(submitError.message)
    } finally {
      setSaving(false)
    }
  }

  const removeRow = async (record) => {
    const id = toNullableNumber(getValue(record, config.idField))
    if (!id) {
      return
    }
    const isConfirmed = window.confirm(`Удалить запись #${id}?`)
    if (!isConfirmed) {
      return
    }
    setSaving(true)
    setError('')
    try {
      await apiRequest(`${config.apiPath}/${id}`, {
        method: 'DELETE',
        token,
      })
      if (editingRecord && toNullableNumber(getValue(editingRecord, config.idField)) === id) {
        startCreate()
      }
      await loadRows()
    } catch (deleteError) {
      setError(deleteError.message)
    } finally {
      setSaving(false)
    }
  }

  return (
    <section className="panel-block">
      <header className="section-header">
        <h3>{config.title}</h3>
        <div className="panel-actions">
          <label className="field field-inline grow">
            <span>Поиск:</span>
            <input
              type="search"
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder="Поиск по строкам..."
            />
          </label>
          <button type="button" className="btn btn-outline" onClick={loadRows} disabled={loading}>
            Обновить
          </button>
          <button
            type="button"
            className="btn btn-primary"
            onClick={startCreate}
            disabled={saving}
          >
            Новая запись
          </button>
        </div>
      </header>

      {error ? <div className="error-banner">{error}</div> : null}

      <div className="split-layout">
        <div className="table-wrap">
          {loading ? <p>Загрузка таблицы...</p> : null}
          {!loading ? (
            <table className="data-table">
              <thead>
                <tr>
                  <th>ID</th>
                  {config.tableColumns.map((column) => (
                    <th key={column.key}>{column.label}</th>
                  ))}
                  <th>Действия</th>
                </tr>
              </thead>
              <tbody>
                {filteredRows.map((record) => {
                  const id = toNullableNumber(getValue(record, config.idField))
                  return (
                    <tr key={id ?? `${config.key}-${Math.random()}`}>
                      <td>{String(getValue(record, config.idField) ?? '—')}</td>
                      {config.tableColumns.map((column) => (
                        <td key={`${id}-${column.key}`}>
                          {formatValue(getValue(record, column.key), column.type)}
                        </td>
                      ))}
                      <td>
                        <div className="actions-row">
                          <button
                            type="button"
                            className="btn btn-outline btn-small"
                            onClick={() => startEdit(record)}
                          >
                            Изменить
                          </button>
                          <button
                            type="button"
                            className="btn btn-danger btn-small"
                            onClick={() => removeRow(record)}
                            disabled={saving}
                          >
                            Удалить
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          ) : null}
        </div>

        <form className="form-card" onSubmit={submitForm}>
          <h3>{mode === 'edit' ? 'Редактирование' : 'Создание записи'}</h3>
          {mode === 'edit' ? (
            <p className="form-meta">
              ID: {String(getValue(editingRecord, config.idField) ?? '—')}
            </p>
          ) : null}
          {formError ? <div className="error-banner">{formError}</div> : null}

          {config.formFields.map((field) => (
            <FieldInput
              key={field.key}
              field={field}
              value={formValues[field.key] ?? ''}
              onChange={(nextValue) =>
                setFormValues((previous) => ({
                  ...previous,
                  [field.key]: nextValue,
                }))
              }
            />
          ))}

          <div className="actions-row">
            <button type="submit" className="btn btn-primary" disabled={saving}>
              {saving ? 'Сохранение...' : mode === 'edit' ? 'Сохранить' : 'Создать'}
            </button>
            <button type="button" className="btn btn-outline" onClick={startCreate}>
              Сбросить
            </button>
          </div>
        </form>
      </div>
    </section>
  )
}

function FieldInput({ field, value, onChange }) {
  if (field.type === 'textarea') {
    return (
      <label className="field">
        <span>{field.label}</span>
        <textarea
          value={value}
          onChange={(event) => onChange(event.target.value)}
          required={Boolean(field.required)}
          rows={4}
        />
      </label>
    )
  }

  if (field.type === 'select') {
    return (
      <label className="field">
        <span>{field.label}</span>
        <select
          value={value}
          onChange={(event) => onChange(event.target.value)}
          required={Boolean(field.required)}
        >
          {(field.options ?? []).map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>
      </label>
    )
  }

  const inputType = field.type === 'datetime-local' ? 'datetime-local' : field.type || 'text'

  return (
    <label className="field">
      <span>{field.label}</span>
      <input
        type={inputType}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        required={Boolean(field.required)}
        step={field.step}
      />
    </label>
  )
}

function StatCard({ label, value }) {
  return (
    <article className="stat-card">
      <p className="stat-label">{label}</p>
      <p className="stat-value">{value}</p>
    </article>
  )
}

function DistributionCard({ title, data }) {
  const entries = Object.entries(data ?? {})
  const total = entries.reduce((sum, [, value]) => sum + value, 0)

  return (
    <article className="distribution-card">
      <h3>{title}</h3>
      <div className="distribution-list">
        {entries.map(([label, value]) => {
          const percent = total > 0 ? (value / total) * 100 : 0
          return (
            <div className="distribution-row" key={label}>
              <div className="distribution-row-head">
                <span>{label}</span>
                <strong>{value}</strong>
              </div>
              <div className="progress">
                <div className="progress-bar" style={{ width: `${percent}%` }} />
              </div>
            </div>
          )
        })}
      </div>
    </article>
  )
}

async function fetchUsers(token) {
  const result = await apiRequest('/api/User', { token })
  return ensureArray(result).sort((a, b) => {
    const aId = toNullableNumber(getValue(a, 'idUser')) ?? 0
    const bId = toNullableNumber(getValue(b, 'idUser')) ?? 0
    return bId - aId
  })
}

function createFormValues(config, record = null) {
  const values = {}
  config.formFields.forEach((field) => {
    const source = record ? getValue(record, field.key) : field.defaultValue ?? ''
    if (field.type === 'datetime-local') {
      values[field.key] = toDateTimeLocalInput(source)
      return
    }
    values[field.key] = source == null ? '' : String(source)
  })
  return values
}

function buildPayload(config, formValues, id = null) {
  const payload = {}
  if (id != null) {
    payload[config.idField] = id
  }
  config.formFields.forEach((field) => {
    payload[field.key] = serializeFieldValue(field, formValues[field.key])
  })
  return payload
}

function serializeFieldValue(field, rawValue) {
  if (field.type === 'number') {
    if (rawValue === '' || rawValue == null) {
      return null
    }
    const parsed = Number(rawValue)
    return Number.isFinite(parsed) ? parsed : null
  }

  if (field.type === 'datetime-local') {
    if (!rawValue) {
      return null
    }
    const date = new Date(rawValue)
    if (Number.isNaN(date.getTime())) {
      return null
    }
    return date.toISOString()
  }

  const text = String(rawValue ?? '')
  const normalized = field.trim === false ? text : text.trim()
  if (!normalized && field.emptyAsNull) {
    return null
  }
  return normalized
}

function resolveRoleAccess(roleId, roleName) {
  const normalized = String(roleName ?? '').toLowerCase()
  const admin =
    normalized.includes('admin') || normalized.includes('админ') || roleId === 1
  const manager =
    admin || normalized.includes('manager') || normalized.includes('менедж') || roleId === 3

  return { admin, manager }
}

function parseJwtSession(token) {
  if (!token) {
    return null
  }

  const payload = parseJwtPayload(token)
  if (!payload) {
    return null
  }

  const expiresAt = toNullableNumber(payload.exp)
  if (expiresAt && Date.now() >= expiresAt * 1000) {
    return null
  }

  const userId = toNullableNumber(payload[USER_ID_CLAIM] ?? payload.nameid)
  const roleId = toNullableNumber(payload[ROLE_CLAIM] ?? payload.role)
  const login = String(payload[LOGIN_CLAIM] ?? payload.unique_name ?? '')

  if (!userId || !roleId) {
    return null
  }

  return {
    userId,
    roleId,
    login,
    expiresAt,
  }
}

function parseJwtPayload(token) {
  try {
    const parts = token.split('.')
    if (parts.length < 2) {
      return null
    }
    const normalized = parts[1].replace(/-/g, '+').replace(/_/g, '/')
    const padded = normalized.padEnd(normalized.length + ((4 - (normalized.length % 4)) % 4), '=')
    const decoded = atob(padded)
    return JSON.parse(decoded)
  } catch {
    return null
  }
}

async function apiRequest(path, options = {}) {
  const {
    method = 'GET',
    token,
    query = undefined,
    body = undefined,
  } = options

  const headers = {
    Accept: 'application/json',
  }

  if (token) {
    headers.Authorization = `Bearer ${token}`
  }

  if (body != null) {
    headers['Content-Type'] = 'application/json'
  }

  const response = await fetch(buildApiUrl(path, query), {
    method,
    headers,
    body: body != null ? JSON.stringify(body) : undefined,
  })

  const contentType = response.headers.get('content-type') ?? ''
  const hasJson = contentType.includes('application/json')
  const hasBody = response.status !== 204
  const payload = hasBody
    ? hasJson
      ? await response.json().catch(() => null)
      : await response.text().catch(() => null)
    : null

  if (!response.ok) {
    throw new Error(extractApiError(payload, response.status))
  }

  return payload
}

function buildApiUrl(path, query) {
  const normalizedPath = path.startsWith('/') ? path : `/${path}`
  const rawBase = API_BASE_URL.replace(/\/+$/, '')
  const rawUrl = rawBase ? `${rawBase}${normalizedPath}` : normalizedPath
  const url = new URL(rawUrl, window.location.origin)

  if (query) {
    Object.entries(query).forEach(([key, value]) => {
      if (value === undefined || value === null || value === '') {
        return
      }
      url.searchParams.set(key, String(value))
    })
  }

  return url.toString()
}

function extractApiError(payload, statusCode) {
  if (typeof payload === 'string' && payload.trim()) {
    return payload
  }
  if (payload && typeof payload === 'object') {
    if (typeof payload.message === 'string' && payload.message) {
      return payload.message
    }
    if (typeof payload.title === 'string' && payload.title) {
      return payload.title
    }
    if (payload.errors && typeof payload.errors === 'object') {
      const first = Object.values(payload.errors)[0]
      if (Array.isArray(first) && first.length > 0) {
        return String(first[0])
      }
    }
  }
  return `Ошибка запроса (${statusCode})`
}

function getValue(record, key) {
  if (!record || typeof record !== 'object') {
    return undefined
  }
  if (Object.prototype.hasOwnProperty.call(record, key)) {
    return record[key]
  }
  const fallback = key.charAt(0).toUpperCase() + key.slice(1)
  if (Object.prototype.hasOwnProperty.call(record, fallback)) {
    return record[fallback]
  }
  return undefined
}

function formatValue(value, type = 'text') {
  if (value == null || value === '') {
    return '—'
  }
  if (type === 'datetime-local') {
    return formatDateTime(value)
  }
  if (Array.isArray(value)) {
    return value.length
  }
  if (typeof value === 'object') {
    return JSON.stringify(value)
  }
  return String(value)
}

function formatDateTime(value) {
  if (!value) {
    return '—'
  }
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) {
    return String(value)
  }
  return date.toLocaleString('ru-RU')
}

function toDateTimeLocalInput(value) {
  if (!value) {
    return ''
  }
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) {
    return ''
  }
  const pad = (part) => String(part).padStart(2, '0')
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`
}

function toNullableNumber(value) {
  if (value === null || value === undefined || value === '') {
    return null
  }
  const parsed = Number(value)
  return Number.isFinite(parsed) ? parsed : null
}

function ensureArray(value) {
  if (Array.isArray(value)) {
    return value
  }
  if (value && Array.isArray(value.items)) {
    return value.items
  }
  return []
}

function countBy(collection, keySelector) {
  return collection.reduce((accumulator, item) => {
    const key = keySelector(item)
    accumulator[key] = (accumulator[key] ?? 0) + 1
    return accumulator
  }, {})
}

function readStoredToken() {
  try {
    return localStorage.getItem(TOKEN_STORAGE_KEY) ?? ''
  } catch {
    return ''
  }
}

function writeStoredToken(token) {
  try {
    localStorage.setItem(TOKEN_STORAGE_KEY, token)
  } catch {
    // ignore storage issues
  }
}

function clearStoredToken() {
  try {
    localStorage.removeItem(TOKEN_STORAGE_KEY)
  } catch {
    // ignore storage issues
  }
}
export default App
