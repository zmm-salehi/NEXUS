
import { useState } from 'react'
import '../App.css'

type ProjectStatus =
  | 'Not Started'
  | 'In Progress'
  | 'Completed'
  | 'On Hold'

type Project = {
  id: number
  name: string
  description: string
  category: string
  progress: number
  tasks: string
  status: ProjectStatus
}

const initialProjects: Project[] = [
  {
    id: 1,
    name: 'NEXUS Platform',
    description: 'Project management platform',
    category: 'Development',
    progress: 65,
    tasks: '13 / 20',
    status: 'In Progress',
  },
  {
    id: 2,
    name: 'Website Redesign',
    description: 'Redesigning company website',
    category: 'Design',
    progress: 85,
    tasks: '17 / 20',
    status: 'In Progress',
  },
  {
    id: 3,
    name: 'Mobile Application',
    description: 'Building a mobile application',
    category: 'Development',
    progress: 30,
    tasks: '6 / 20',
    status: 'In Progress',
  },
]

function Projects() {
  const [projects, setProjects] = useState<Project[]>(initialProjects)
  const [isFormOpen, setIsFormOpen] = useState(false)
  const [editingProjectId, setEditingProjectId] = useState<number | null>(null)

  const [name, setName] = useState('')
  const [description, setDescription] = useState('')
  const [category, setCategory] = useState('Development')

  function resetForm() {
    setName('')
    setDescription('')
    setCategory('Development')
    setEditingProjectId(null)
    setIsFormOpen(false)
  }

  function handleCreateProject(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault()

    const newProject: Project = {
      id: Date.now(),
      name,
      description,
      category,
      progress: 0,
      tasks: '0 / 0',
      status: 'Not Started',
    }

    setProjects((currentProjects) => [...currentProjects, newProject])
    resetForm()
  }

  function handleEditProject(project: Project) {
    setEditingProjectId(project.id)
    setName(project.name)
    setDescription(project.description)
    setCategory(project.category)
    setIsFormOpen(true)
  }

  function handleUpdateProject(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault()

    setProjects((currentProjects) =>
      currentProjects.map((project) =>
        project.id === editingProjectId
          ? { ...project, name, description, category }
          : project
      )
    )

    resetForm()
  }

  function handleDeleteProject(id: number) {
    const confirmed = window.confirm(
      'Are you sure you want to delete this project?'
    )

    if (!confirmed) return

    setProjects((currentProjects) =>
      currentProjects.filter((project) => project.id !== id)
    )
  }

  function handleChangeStatus(id: number, status: ProjectStatus) {
    setProjects((currentProjects) =>
      currentProjects.map((project) =>
        project.id === id
          ? {
              ...project,
              status,
              progress: status === 'Completed' ? 100 : project.progress,
            }
          : project
      )
    )
  }

  return (
    <div className="projects-page">
      <div className="projects-header">
        <div>
          <h1>Projects</h1>
          <p>Manage and track all your projects.</p>
        </div>

        <button
          className="create-project-btn"
          onClick={() => {
            resetForm()
            setIsFormOpen(true)
          }}
        >
          + New Project
        </button>
      </div>

      {isFormOpen && (
        <form
          className="project-form"
          onSubmit={
            editingProjectId !== null
              ? handleUpdateProject
              : handleCreateProject
          }
        >
          <h2>
            {editingProjectId !== null ? 'Edit Project' : 'Create New Project'}
          </h2>

          <input
            type="text"
            placeholder="Project name"
            value={name}
            onChange={(event) => setName(event.target.value)}
            required
          />

          <textarea
            placeholder="Project description"
            value={description}
            onChange={(event) => setDescription(event.target.value)}
            required
          />

          <select
            value={category}
            onChange={(event) => setCategory(event.target.value)}
          >
            <option value="Development">Development</option>
            <option value="Design">Design</option>
            <option value="Marketing">Marketing</option>
            <option value="Research">Research</option>
          </select>

          <div className="project-form-actions">
            <button type="submit" className="create-project-btn">
              {editingProjectId !== null ? 'Save Changes' : 'Create Project'}
            </button>

            <button
              type="button"
              className="cancel-project-btn"
              onClick={resetForm}
            >
              Cancel
            </button>
          </div>
        </form>
      )}

      <div className="projects-grid">
        {projects.map((project) => (
          <div className="project-card" key={project.id}>
            <div className="project-card-top">
              <span className="project-category">{project.category}</span>

              <select
                className="project-status-select"
                value={project.status}
                onChange={(event) =>
                  handleChangeStatus(
                    project.id,
                    event.target.value as ProjectStatus
                  )
                }
              >
                <option value="Not Started">Not Started</option>
                <option value="In Progress">In Progress</option>
                <option value="Completed">Completed</option>
                <option value="On Hold">On Hold</option>
              </select>
            </div>

            <h2>{project.name}</h2>
            <p className="project-description">{project.description}</p>

            <div className="project-progress-info">
              <span>Progress</span>
              <strong>{project.progress}%</strong>
            </div>

            <div className="project-progress-bar">
              <div
                className="project-progress-fill"
                style={{ width: `${project.progress}%` }}
              />
            </div>

            <div className="project-card-footer">
              <span>Tasks</span>
              <strong>{project.tasks}</strong>
            </div>

            <div className="project-actions">
              <button
                className="edit-project-btn"
                onClick={() => handleEditProject(project)}
              >
                Edit
              </button>

              <button
                className="delete-project-btn"
                onClick={() => handleDeleteProject(project.id)}
              >
                Delete
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export default Projects
